import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart';
import 'package:googleapis_auth/googleapis_auth.dart'
    show ServerRequestFailedException;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stage_cue/core/sync/google_drive_client.dart';
import 'package:stage_cue/core/sync/google_drive_desktop_auth.dart';
import 'package:stage_cue/core/sync/oauth_secure_store.dart';

class _MockSignIn extends Mock implements GoogleSignIn {}

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

/// ID token non signé : seule sa charge utile est lue.
String _idToken(Map<String, Object> claims) {
  String part(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${part({'alg': 'none'})}.${part(claims)}.sig';
}

/// Session stockée et consentement OAuth desktop, sans réseau : coffre en
/// mémoire et réponses HTTP factices (`http.runWithClient`).
void main() {
  late MemoryOAuthSecretStore store;
  late _MockSignIn signIn;
  late GoogleDriveDesktopAuthenticator authenticator;

  setUp(() {
    store = MemoryOAuthSecretStore();
    OAuthSecureStore.debugReplace(store);
    signIn = _MockSignIn();
    when(signIn.lightweightSignIn).thenAnswer((_) async => null);
    when(signIn.signOut).thenAnswer((_) async {});
    authenticator = GoogleDriveDesktopAuthenticator(googleSignIn: signIn);
  });

  tearDown(() => OAuthSecureStore.debugReplace(MemoryOAuthSecretStore()));

  Future<void> storeToken(Map<String, Object?> token) => store.write(
    OAuthSecureKeys.driveToken,
    jsonEncode({'access_token': 'at', ...token}),
  );

  Future<T> online<T>(Future<T> Function() body, {Object? userInfo}) =>
      http.runWithClient(
        body,
        () => MockClient(
          (_) async => userInfo == null
              ? http.Response('', 401)
              : http.Response(jsonEncode(userInfo), 200, headers: _jsonHeaders),
        ),
      );

  final future = DateTime.now().toUtc().add(const Duration(hours: 1));
  final past = DateTime.now().toUtc().subtract(const Duration(hours: 1));

  group('connectSilently', () {
    test('rien de stocké : pas de client', () async {
      expect(await online(authenticator.connectSilently), isNull);
    });

    test('jeton illisible : pas de client, sans lever', () async {
      await store.write(OAuthSecureKeys.driveToken, '{tronqué');
      expect(await online(authenticator.connectSilently), isNull);
    });

    test('jeton périmé sans refresh token : pas de client', () async {
      await storeToken({'expires_at': past.toIso8601String()});
      expect(await online(authenticator.connectSilently), isNull);
    });

    test('jeton encore valide : client et profil de l\'ID token', () async {
      await storeToken({
        'expires_at': future.toIso8601String(),
        'scope': 'openid email',
        'id_token': _idToken({'email': 'a@b.fr', 'name': 'Ada'}),
      });

      final client = await online(authenticator.connectSilently);

      expect(client, isA<GoogleDriveClient>());
      expect(authenticator.accountEmail, 'a@b.fr');
      expect(authenticator.accountProfile?.displayName, 'Ada');
      (client! as GoogleDriveClient).dispose();
    });

    test('jeton périmé mais renouvelable : client ; userinfo complète le '
        'profil', () async {
      await storeToken({
        'expires_at': past.toIso8601String(),
        'refresh_token': 'rt',
        'id_token': _idToken({'email': 'a@b.fr'}),
      });

      final client = await online(
        authenticator.connectSilently,
        userInfo: {'email': 'z@z.fr', 'name': 'Zoé', 'picture': 'p'},
      );

      expect(client, isNotNull);
      expect(authenticator.accountEmail, 'a@b.fr', reason: 'ID token prime');
      expect(authenticator.accountProfile?.displayName, 'Zoé');
      expect(authenticator.accountProfile?.photoUrl, 'p');
      (client! as GoogleDriveClient).dispose();
    });
  });

  group('profil du compte', () {
    test('restauré depuis userinfo quand l\'ID token est illisible', () async {
      await storeToken({'id_token': 'x.!!!.y'});

      await online(
        authenticator.restoreAccountProfile,
        userInfo: {'email': 'z@z.fr'},
      );

      expect(authenticator.accountEmail, 'z@z.fr');
    });

    test('nul quand aucune source ne donne d\'e-mail', () async {
      await storeToken({
        'id_token': _idToken({'sub': '1'}),
      });

      await online(authenticator.refreshAccountProfile);

      expect(authenticator.accountProfile, isNull);
    });

    test('nul sans session stockée', () async {
      await online(authenticator.refreshAccountProfile);
      expect(authenticator.accountProfile, isNull);
    });
  });

  test('signOut déconnecte et oublie le profil', () async {
    await storeToken({
      'id_token': _idToken({'email': 'a@b.fr'}),
    });
    await online(authenticator.refreshAccountProfile);

    await authenticator.signOut();

    expect(authenticator.accountProfile, isNull);
    verify(signIn.signOut).called(1);
  });

  test('client OAuth mal configuré : reconnu, les autres erreurs non', () {
    ServerRequestFailedException failed(String message) =>
        ServerRequestFailedException(
          message,
          statusCode: 401,
          responseContent: null,
        );
    const isConfigurationError =
        GoogleDriveDesktopAuthenticator.isOAuthClientConfigurationError;

    expect(isConfigurationError(failed('unauthorized_client')), isTrue);
    expect(isConfigurationError(failed('invalid_client')), isTrue);
    expect(isConfigurationError(failed('invalid_grant')), isFalse);
    expect(isConfigurationError(StateError('invalid_client')), isFalse);
  });

  test('connect : consentement avec prompt=consent, jeton stocké', () async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    Uri? consent;

    /// Le navigateur : Google redirige vers l'app avec un code. Vrai
    /// `HttpClient`, hors du client factice.
    Future<void> browser(Uri url) async {
      consent = url;
      final redirect = Uri.parse(url.queryParameters['redirect_uri']!);
      final client = HttpClient();
      try {
        final request = await client.getUrl(
          redirect.replace(
            queryParameters: {
              'code': 'c',
              'state': url.queryParameters['state']!,
            },
          ),
        );
        await (await request.close()).drain<void>();
      } finally {
        client.close(force: true);
      }
    }

    authenticator = GoogleDriveDesktopAuthenticator(
      googleSignIn: signIn,
      consentPort: port,
      openBrowser: (url) async => unawaited(browser(url)),
    );

    final client = await http.runWithClient(
      authenticator.connect,
      () => MockClient((request) async {
        if (request.url.path.endsWith('/token')) {
          return http.Response(
            jsonEncode({
              'access_token': 'new',
              'refresh_token': 'rt',
              'token_type': 'Bearer',
              'expires_in': 3600,
              'scope': 'openid',
              'id_token': _idToken({'email': 'a@b.fr'}),
            }),
            200,
            headers: _jsonHeaders,
          );
        }
        return http.Response('', 401);
      }),
    );

    expect(client, isNotNull);
    expect(consent!.queryParameters['prompt'], 'consent');
    expect(consent!.queryParameters['access_type'], 'offline');
    final saved =
        jsonDecode(store.values[OAuthSecureKeys.driveToken]!)
            as Map<String, dynamic>;
    expect(saved['access_token'], 'new');
    expect(saved['refresh_token'], 'rt');
    expect(authenticator.accountEmail, 'a@b.fr');
    (client! as GoogleDriveClient).dispose();
  });
}
