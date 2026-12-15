import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/auth_io.dart' as auth;
import 'package:http/http.dart' as http;
import 'drive_account_profile.dart';
import 'drive_client.dart';
import 'google_drive_client.dart';
import 'google_oauth_config.dart';
import 'oauth_secure_store.dart';
import 'sync_log.dart';

const String _kExpiresAtKey = 'expires_at';
const Duration _kDefaultAccessTokenLifetime = Duration(minutes: 55);

/// Page affichée dans le navigateur après un consentement OAuth réussi.
/// Auto-suffisante (aucune ressource externe : CSP navigateur + hors-ligne),
/// adaptée au thème clair/sombre, et invite l'utilisateur à revenir dans
/// l'app. On ne tente pas `window.close()` : les navigateurs le bloquent pour
/// un onglet ouvert par le système, ça n'aboutirait qu'à un échec silencieux.
const String _kPostAuthPageHtml = '''
<!doctype html>
<html lang="fr">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Stage Cue — Connexion réussie</title>
<style>
  :root { color-scheme: light dark; }
  * { box-sizing: border-box; }
  body {
    margin: 0; min-height: 100vh; display: flex;
    align-items: center; justify-content: center;
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
    background: #f5f5f7; color: #1d1d1f;
  }
  .card {
    max-width: 420px; margin: 24px; padding: 40px 32px; text-align: center;
    background: #ffffff; border-radius: 16px;
    box-shadow: 0 8px 40px rgba(0,0,0,0.08);
  }
  .badge {
    width: 64px; height: 64px; margin: 0 auto 20px; border-radius: 50%;
    display: flex; align-items: center; justify-content: center;
    background: #e8f5e9;
  }
  .badge svg { width: 34px; height: 34px; stroke: #2e7d32; }
  h1 { margin: 0 0 10px; font-size: 20px; font-weight: 600; }
  p { margin: 0; font-size: 15px; line-height: 1.5; opacity: 0.7; }
  .hint { margin-top: 18px; font-size: 13px; opacity: 0.5; }
  @media (prefers-color-scheme: dark) {
    body { background: #1c1c1e; color: #f5f5f7; }
    .card { background: #2c2c2e; box-shadow: 0 8px 40px rgba(0,0,0,0.4); }
    .badge { background: rgba(46,125,50,0.22); }
    .badge svg { stroke: #81c784; }
  }
</style>
</head>
<body>
  <div class="card">
    <div class="badge">
      <svg viewBox="0 0 24 24" fill="none" stroke-width="2.5"
           stroke-linecap="round" stroke-linejoin="round">
        <path d="M20 6 9 17l-5-5"></path>
      </svg>
    </div>
    <h1>Connexion réussie</h1>
    <p>Votre compte Google est maintenant relié à Stage Cue.</p>
    <p class="hint">Vous pouvez fermer cet onglet et revenir à l'application.</p>
  </div>
</body>
</html>
''';

/// Port de redirection du consentement OAuth. Doit correspondre à l'URI
/// `http://localhost:8000` déclarée dans la console Google Cloud (c'est le port
/// par défaut qu'utilisait `google_sign_in_all_platforms`).
const int _kConsentRedirectPort = 8000;

/// Au-delà, on considère que l'utilisateur a abandonné le navigateur.
const Duration _kConsentTimeout = Duration(minutes: 2);

const List<String> _kDriveScopes = [
  'openid',
  drive.DriveApi.driveScope,
  drive.DriveApi.driveFileScope,
  drive.DriveApi.driveReadonlyScope,
  'https://www.googleapis.com/auth/userinfo.email',
  'https://www.googleapis.com/auth/userinfo.profile',
];

/// Authentification Google Drive sur Windows/Linux via OAuth navigateur.
class GoogleDriveDesktopAuthenticator implements DriveAuthenticator {
  GoogleDriveDesktopAuthenticator({
    GoogleSignIn? googleSignIn,
    int consentPort = _kConsentRedirectPort,
    Duration consentTimeout = _kConsentTimeout,
    Future<void> Function(Uri url)? openBrowser,
  }) : _googleSignIn = googleSignIn,
       _consentPort = consentPort,
       _consentTimeout = consentTimeout,
       _openBrowser = openBrowser ?? _launchBrowser;

  final GoogleSignIn? _googleSignIn;
  final int _consentPort;
  final Duration _consentTimeout;
  final Future<void> Function(Uri url) _openBrowser;
  GoogleSignIn? _resolvedSignIn;
  DriveAccountProfile? _cachedProfile;
  StreamSubscription<auth.AccessCredentials>? _credentialSubscription;

  GoogleSignIn get _signIn =>
      _resolvedSignIn ??= _googleSignIn ?? _createSignIn();

  static GoogleSignIn _createSignIn() {
    if (!GoogleOAuthConfig.isConfigured) {
      throw GoogleOAuthNotConfiguredException(GoogleOAuthConfig.setupHint);
    }

    return GoogleSignIn(
      params: GoogleSignInParams(
        clientId: GoogleOAuthConfig.clientId,
        clientSecret: GoogleOAuthConfig.clientSecret,
        saveAccessToken: _saveStoredToken,
        retrieveAccessToken: _readStoredToken,
        deleteAccessToken: _deleteStoredToken,
        scopes: _kDriveScopes,
        customPostAuthPage: _kPostAuthPageHtml,
      ),
    );
  }

  @override
  String? get accountEmail => _cachedProfile?.email;

  @override
  DriveAccountProfile? get accountProfile => _cachedProfile;

  @override
  Future<void> restoreAccountProfile() async {
    await refreshAccountProfile();
  }

  @override
  Future<void> refreshAccountProfile() async {
    await _signIn.lightweightSignIn();
    final stored = await _loadStoredCredentials();
    if (stored == null) {
      _cachedProfile = null;
      return;
    }
    try {
      _cachedProfile = await _resolveProfileFromStored(stored);
    } catch (error) {
      if (isOAuthClientConfigurationError(error)) {
        await _invalidateStoredSession();
      }
      _cachedProfile = null;
    }
  }

  /// Profil depuis le stockage local (access token + id_token, sans refresh).
  Future<DriveAccountProfile?> _resolveProfileFromStored(
    _StoredCredentials stored,
  ) async {
    return _resolveProfile(stored.credentials);
  }

  /// Vrai si [error] indique un client OAuth mal configuré ou des jetons
  /// émis pour un autre client (refresh impossible).
  static bool isOAuthClientConfigurationError(Object error) {
    if (error is! auth.ServerRequestFailedException) {
      return false;
    }
    final message = error.message.toLowerCase();
    return message.contains('unauthorized_client') ||
        message.contains('invalid_client');
  }

  Future<void> _invalidateStoredSession() async {
    await signOut();
  }

  Future<DriveClient?> _clientForCredentials(
    GoogleSignInCredentials credentials, {
    DateTime? accessTokenExpiry,
  }) async {
    _cachedProfile = await _resolveProfile(credentials);
    final authClient = _createAuthHttpClient(
      credentials,
      accessTokenExpiry: accessTokenExpiry,
    );
    if (authClient == null) {
      return null;
    }
    return GoogleDriveClient(drive.DriveApi(authClient), authClient);
  }

  http.Client? _createAuthHttpClient(
    GoogleSignInCredentials credentials, {
    DateTime? accessTokenExpiry,
  }) {
    final scopes = credentials.scopes.isEmpty
        ? _kDriveScopes
        : credentials.scopes;
    final expiry =
        accessTokenExpiry ??
        DateTime.now().toUtc().subtract(const Duration(seconds: 1));
    final refreshToken = credentials.refreshToken;

    if (refreshToken != null && refreshToken.isNotEmpty) {
      final accessCreds = auth.AccessCredentials(
        auth.AccessToken(
          credentials.tokenType ?? 'Bearer',
          credentials.accessToken,
          expiry,
        ),
        refreshToken,
        scopes,
        idToken: credentials.idToken,
      );

      final client = auth.autoRefreshingClient(
        auth.ClientId(
          GoogleOAuthConfig.clientId,
          GoogleOAuthConfig.clientSecret,
        ),
        accessCreds,
        http.Client(),
      );
      _listenCredentialUpdates(client, credentials);
      return client;
    }

    return auth.authenticatedClient(
      http.Client(),
      auth.AccessCredentials(
        auth.AccessToken(
          credentials.tokenType ?? 'Bearer',
          credentials.accessToken,
          expiry,
        ),
        null,
        scopes,
        idToken: credentials.idToken,
      ),
    );
  }

  void _listenCredentialUpdates(
    auth.AutoRefreshingAuthClient client,
    GoogleSignInCredentials base,
  ) {
    _credentialSubscription?.cancel();
    _credentialSubscription = client.credentialUpdates.listen((creds) {
      SyncLog.driveTokenRefreshed(
        validFor: creds.accessToken.expiry.difference(DateTime.now().toUtc()),
      );
      unawaited(_persistRefreshedCredentials(base, creds));
    });
  }

  @override
  Future<DriveClient?> connect() async {
    final obtained = await _requestConsent();
    if (obtained == null) {
      return null;
    }
    final refreshToken = obtained.refreshToken;
    SyncLog.driveCredentialsIssued(
      hasRefreshToken: refreshToken != null && refreshToken.isNotEmpty,
      scopeCount: obtained.scopes.length,
    );
    final credentials = GoogleSignInCredentials(
      accessToken: obtained.accessToken.data,
      refreshToken: refreshToken,
      scopes: obtained.scopes,
      tokenType: obtained.accessToken.type,
      idToken: obtained.idToken,
    );
    await _persistRefreshedCredentials(credentials, obtained);
    return _clientForCredentials(
      credentials,
      accessTokenExpiry: obtained.accessToken.expiry,
    );
  }

  /// Consentement OAuth dans le navigateur. Null si abandonné ou délai dépassé.
  ///
  /// On n'utilise pas `GoogleSignIn.signIn()` / `signInOnline()` : leur URL
  /// d'autorisation n'a pas `prompt=consent`. Or, tant que l'utilisateur a déjà
  /// accordé l'accès, Google saute l'écran de consentement **et ne renvoie pas
  /// de refresh token** — la session mourait alors au bout d'une heure, sans
  /// renouvellement possible. Avec `prompt=consent` le refresh token est
  /// toujours émis. (`signIn()` relisait en plus le jeton stocké sans ouvrir le
  /// navigateur.)
  Future<auth.AccessCredentials?> _requestConsent() {
    // Un seul serveur de redirection à la fois (le port est fixe) : un second
    // clic pendant l'attente rouvre simplement la page de consentement au lieu
    // de lier une deuxième fois le port 8000.
    final pending = _pendingConsent;
    if (pending != null) {
      final url = _pendingConsentUrl;
      if (url != null) {
        unawaited(_openConsentPage(url));
      }
      return pending;
    }
    final attempt = _runConsent().whenComplete(() {
      _pendingConsent = null;
      _pendingConsentUrl = null;
    });
    return _pendingConsent = attempt;
  }

  Future<auth.AccessCredentials?>? _pendingConsent;
  String? _pendingConsentUrl;

  Future<auth.AccessCredentials?> _runConsent() async {
    SyncLog.info(
      'Drive : consentement OAuth — navigateur ouvert, en attente de la '
      'réponse.',
    );
    final httpClient = http.Client();
    try {
      return await auth
          .obtainAccessCredentialsViaUserConsent(
            auth.ClientId(
              GoogleOAuthConfig.clientId,
              GoogleOAuthConfig.clientSecret,
            ),
            _kDriveScopes,
            httpClient,
            (url) {
              _pendingConsentUrl = url;
              unawaited(_openConsentPage(url));
            },
            listenPort: _consentPort,
            customPostAuthPage: _kPostAuthPageHtml,
          )
          .timeout(_consentTimeout);
    } on TimeoutException {
      SyncLog.warn(
        'Drive : consentement OAuth abandonné — aucune réponse du navigateur '
        'en ${_consentTimeout.inSeconds} s.',
      );
      await _releaseConsentPort();
      return null;
    } on auth.UserConsentException catch (e) {
      SyncLog.warn('Drive : consentement OAuth refusé — ${e.message}');
      return null;
    } finally {
      httpClient.close();
    }
  }

  /// `Future.timeout` n'annule pas le flux de `googleapis_auth`, qui reste
  /// suspendu sur `server.first` avec le port 8000 lié : la tentative suivante
  /// échouait alors avec « Failed to create server socket ». Une requête
  /// bidon fait aboutir ce `first` (le flux la rejette, sans état valide) et
  /// son `finally` ferme le serveur.
  Future<void> _releaseConsentPort() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 2);
    try {
      final request = await client.getUrl(
        Uri.http('localhost:$_consentPort', '/'),
      );
      await (await request.close()).drain<void>();
    } catch (e) {
      SyncLog.warn('Drive : port de consentement non libéré — $e');
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _openConsentPage(String url) async {
    final uri = Uri.parse(url);
    final target = uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        'access_type': 'offline',
        'prompt': 'consent',
      },
    );
    await _openBrowser(target);
  }

  // Pas de `url_launcher` dans le projet : on lance l'opener natif (cf.
  // l'ouverture du dossier des logs).
  static Future<void> _launchBrowser(Uri target) async {
    final (String executable, List<String> args) = Platform.isWindows
        ? ('rundll32', ['url.dll,FileProtocolHandler', target.toString()])
        : Platform.isMacOS
        ? ('open', [target.toString()])
        : ('xdg-open', [target.toString()]);
    try {
      await Process.start(executable, args, mode: ProcessStartMode.detached);
    } catch (e) {
      SyncLog.warn(
        'Drive : navigateur impossible à ouvrir pour le consentement — $e',
      );
    }
  }

  @override
  Future<DriveClient?> connectSilently() async {
    await _signIn.lightweightSignIn();
    final stored = await _loadStoredCredentials();
    if (stored == null) {
      return null;
    }

    final expiry = stored.expiresAt;
    final storedRefreshToken = stored.credentials.refreshToken;
    SyncLog.driveStoredSession(
      hasRefreshToken:
          storedRefreshToken != null && storedRefreshToken.isNotEmpty,
      expiresIn: expiry?.difference(DateTime.now().toUtc()),
      scopeCount: stored.credentials.scopes.length,
    );
    final canRefresh =
        storedRefreshToken != null && storedRefreshToken.isNotEmpty;
    final accessTokenExpired =
        expiry == null || expiry.isBefore(DateTime.now());
    if (!canRefresh && accessTokenExpired) {
      // Jeton périmé et rien pour en obtenir un autre : renvoyer un client
      // ferait afficher « Connecté » pour une session qui échouera au premier
      // appel. La raison est déjà journalisée par `driveStoredSession`.
      return null;
    }
    final accessTokenExpiry = expiry == null || expiry.isBefore(DateTime.now())
        ? DateTime.now().toUtc().subtract(const Duration(seconds: 1))
        : expiry;

    try {
      return await _clientForCredentials(
        stored.credentials,
        accessTokenExpiry: accessTokenExpiry,
      );
    } catch (error) {
      if (isOAuthClientConfigurationError(error)) {
        await _invalidateStoredSession();
      }
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    await _credentialSubscription?.cancel();
    _credentialSubscription = null;
    _cachedProfile = null;
    await _signIn.signOut();
  }

  static Future<void> _saveStoredToken(String tokenJson) async {
    final map = Map<String, dynamic>.from(jsonDecode(tokenJson) as Map);
    map.putIfAbsent(
      _kExpiresAtKey,
      () => DateTime.now()
          .toUtc()
          .add(_kDefaultAccessTokenLifetime)
          .toIso8601String(),
    );
    await OAuthSecureStore.writeDriveToken(jsonEncode(map));
  }

  static Future<String?> _readStoredToken() =>
      OAuthSecureStore.readDriveToken();

  static Future<void> _deleteStoredToken() =>
      OAuthSecureStore.deleteDriveToken();

  static Future<_StoredCredentials?> _loadStoredCredentials() async {
    final raw = await _readStoredToken();
    if (raw == null) {
      return null;
    }

    try {
      final map = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      final expiresRaw = map[_kExpiresAtKey];
      final expiresAt = expiresRaw is String
          ? DateTime.tryParse(expiresRaw)?.toUtc()
          : null;
      return _StoredCredentials(
        credentials: _credentialsFromStoredMap(map),
        expiresAt: expiresAt,
      );
    } catch (e) {
      // Symptôme visible par l'utilisateur — « pourquoi dois-je me reconnecter
      // alors que j'étais connecté hier ? » — et jusqu'ici sans aucune trace :
      // la reconnexion silencieuse échouait sans dire que le jeton stocké était
      // simplement illisible (format changé, écriture tronquée).
      SyncLog.warn(
        'Identifiants Drive stockés illisibles, reconnexion interactive '
        'nécessaire — $e',
      );
      return null;
    }
  }

  static GoogleSignInCredentials _credentialsFromStoredMap(
    Map<String, dynamic> map,
  ) {
    return GoogleSignInCredentials(
      accessToken: map['access_token'] as String,
      refreshToken: map['refresh_token'] as String?,
      scopes: _parseScopes(map['scope']),
      tokenType: map['token_type'] as String?,
      idToken: map['id_token'] as String?,
    );
  }

  static List<String> _parseScopes(dynamic raw) {
    if (raw is List) {
      return raw.cast<String>();
    }
    if (raw is String && raw.isNotEmpty) {
      return raw.split(' ').where((scope) => scope.isNotEmpty).toList();
    }
    return const [];
  }

  static Future<void> _persistRefreshedCredentials(
    GoogleSignInCredentials base,
    auth.AccessCredentials creds,
  ) async {
    final payload = <String, dynamic>{
      'access_token': creds.accessToken.data,
      'refresh_token': creds.refreshToken ?? base.refreshToken,
      'scope': creds.scopes,
      'token_type': creds.accessToken.type,
      _kExpiresAtKey: creds.accessToken.expiry.toIso8601String(),
    };
    final idToken = creds.idToken ?? base.idToken;
    if (idToken != null) {
      payload['id_token'] = idToken;
    }
    try {
      await _saveStoredToken(jsonEncode(payload));
    } catch (e) {
      // Appelé en `unawaited` : sans ce garde l'échec d'écriture serait une
      // erreur non gérée, et le jeton périmé serait relu au lancement suivant.
      SyncLog.driveTokenPersistFailed(e);
    }
  }

  static Future<DriveAccountProfile?> _resolveProfile(
    GoogleSignInCredentials credentials,
  ) async {
    final fromIdToken = _profileFromIdToken(credentials.idToken);
    final fromUserInfo = await _profileFromUserInfo(credentials.accessToken);

    if (fromIdToken == null && fromUserInfo == null) {
      // On journalise l'ISSUE, pas chaque tentative : échouer sur une des deux
      // sources est normal (elles se replient l'une sur l'autre), échouer sur
      // les deux se voit dans l'UI — ni e-mail ni avatar de compte — sans que
      // rien n'en explique la cause.
      SyncLog.warn(
        'Profil de compte Drive introuvable : ni l\'ID token ni userinfo n\'ont '
        'donné d\'e-mail. Connexion fonctionnelle, identité non affichée.',
      );
      return null;
    }
    if (fromIdToken == null) {
      return fromUserInfo;
    }
    if (fromUserInfo == null) {
      return fromIdToken;
    }

    return DriveAccountProfile(
      email: fromIdToken.email,
      displayName: fromUserInfo.displayName ?? fromIdToken.displayName,
      photoUrl: fromUserInfo.photoUrl ?? fromIdToken.photoUrl,
    );
  }

  static Future<DriveAccountProfile?> _profileFromUserInfo(
    String accessToken,
  ) async {
    for (final path in ['/oauth2/v3/userinfo', '/oauth2/v2/userinfo']) {
      try {
        final response = await http.get(
          Uri.https('www.googleapis.com', path),
          headers: {'Authorization': 'Bearer $accessToken'},
        );
        if (response.statusCode != 200) {
          continue;
        }

        final payload = jsonDecode(response.body) as Map<String, dynamic>;
        final email = payload['email'] as String?;
        if (email == null || email.isEmpty) {
          continue;
        }

        return DriveAccountProfile(
          email: email,
          displayName: payload['name'] as String?,
          photoUrl: payload['picture'] as String?,
        );
      } catch (e) {
        // Tentative individuelle : trace seulement. Le premier endpoint qui
        // échoue est un cas courant, le second prend le relais — l'échec des
        // deux est signalé par l'appelant.
        SyncLog.trace('userinfo $path indisponible — $e');
        continue;
      }
    }
    return null;
  }

  static DriveAccountProfile? _profileFromIdToken(String? idToken) {
    if (idToken == null) {
      return null;
    }

    try {
      final parts = idToken.split('.');
      if (parts.length < 2) {
        return null;
      }
      final normalized = base64Url.normalize(parts[1]);
      final payload =
          jsonDecode(utf8.decode(base64Url.decode(normalized)))
              as Map<String, dynamic>;
      final email = payload['email'] as String?;
      if (email == null || email.isEmpty) {
        return null;
      }
      return DriveAccountProfile(
        email: email,
        displayName: payload['name'] as String?,
        photoUrl: payload['picture'] as String?,
      );
    } catch (e) {
      SyncLog.trace('ID token illisible — $e');
      return null;
    }
  }
}

class _StoredCredentials {
  const _StoredCredentials({
    required this.credentials,
    required this.expiresAt,
  });

  final GoogleSignInCredentials credentials;
  final DateTime? expiresAt;
}
