import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:googleapis_auth/googleapis_auth.dart'
    show AccessDeniedException, ServerRequestFailedException;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stage_cue/core/sync/drive_client.dart';
import 'package:stage_cue/core/sync/drive_models.dart';
import 'package:stage_cue/core/sync/google_drive_client.dart';

/// Comportement du client Drive face à des réponses factices : pagination,
/// lecture des deltas, traduction des erreurs. La politique de réessai est
/// couverte par `google_drive_client_guard_test.dart`.
void main() {
  const jsonHeaders = {'content-type': 'application/json; charset=utf-8'};

  final requests = <http.BaseRequest>[];

  GoogleDriveClient clientWith(
    Future<http.Response> Function(http.Request) handler,
  ) {
    requests.clear();
    final http.Client httpClient = MockClient((request) {
      requests.add(request);
      return handler(request);
    });
    return GoogleDriveClient(drive.DriveApi(httpClient), httpClient);
  }

  http.Response ok(Object body) =>
      http.Response(jsonEncode(body), 200, headers: jsonHeaders);

  http.Response failure(int status, [String reason = 'x']) => http.Response(
    jsonEncode({
      'error': {
        'code': status,
        'message': reason,
        'errors': [
          {'reason': reason, 'message': reason},
        ],
      },
    }),
    status,
    headers: jsonHeaders,
  );

  /// Répond page par page : `pageToken` absent = première.
  GoogleDriveClient paged(Map<String?, Object> pages) => clientWith(
    (request) async => ok(pages[request.url.queryParameters['pageToken']]!),
  );

  Matcher throwsDescribed(String fragment) => throwsA(
    isA<DriveRequestException>().having(
      (e) => e.message,
      'message',
      contains(fragment),
    ),
  );

  group('listings', () {
    test('listSharedDrives : toutes les pages, triées sans la casse', () async {
      final client = paged({
        null: {
          'drives': [
            {'id': '2', 'name': 'zoo'},
            {'id': '3'},
          ],
          'nextPageToken': 'p2',
        },
        'p2': {
          'drives': [
            {'id': '1', 'name': 'Archives'},
          ],
        },
      });

      final drives = await client.listSharedDrives();

      expect(drives.map((d) => d.name), ['Archives', 'zoo']);
    });

    test('listFolder : pagine et lit les métadonnées', () async {
      final client = paged({
        null: {
          'files': [
            {
              'id': 'a',
              'name': 'a.wav',
              'size': '12',
              'md5Checksum': 'h',
              'modifiedTime': '2026-01-02T03:04:05.000Z',
            },
          ],
          'nextPageToken': 'p2',
        },
        'p2': {
          'files': [
            {'id': 'b'},
          ],
        },
      });

      final files = await client.listFolder("l'été", sharedDriveId: 'd1');

      expect(files.map((f) => f.id), ['a', 'b']);
      expect(files.first.name, 'a.wav');
      final query = requests.first.url.queryParameters;
      expect(query['q'], contains(r"'l\'été' in parents"));
      expect(query['corpora'], 'drive');
      expect(query['driveId'], 'd1');
    });

    test('listSharedWithMeFolders : ne demande que les dossiers', () async {
      final client = paged({
        null: {'files': <Object>[]},
      });

      expect(await client.listSharedWithMeFolders(), isEmpty);
      expect(
        requests.single.url.queryParameters['q'],
        contains('sharedWithMe = true'),
      );
    });

    test('findInFolder : null quand rien ne correspond', () async {
      final client = paged({
        null: {'files': <Object>[]},
      });
      expect(await client.findInFolder(parentId: 'p', name: 'n'), isNull);
    });

    test('findInFolders : découpe en lots de 40 et garde le premier fichier '
        'par dossier', () async {
      var call = 0;
      final client = clientWith((request) async {
        call++;
        return ok({
          'files': [
            {
              'id': 'f$call',
              'name': 'n',
              'parents': ['d0'],
            },
            {
              'id': 'g$call',
              'name': 'n',
              'parents': ['d$call'],
            },
          ],
        });
      });

      final found = await client.findInFolders(
        parentIds: [for (var i = 0; i < 41; i++) 'd$i'],
        name: 'n',
      );

      expect(requests, hasLength(2));
      expect(found['d0']!.id, 'f1');
      expect(found.keys, containsAll(['d0', 'd1', 'd2']));
    });

    test('findInFolders : aucun dossier, aucune requête', () async {
      final client = clientWith((_) async => failure(500));
      expect(await client.findInFolders(parentIds: [], name: 'n'), isEmpty);
      expect(requests, isEmpty);
    });
  });

  group('delta', () {
    test('listChanges : retrait, corbeille et fichier absent comptent comme '
        'disparitions', () async {
      final client = paged({
        't': {
          'changes': [
            {'fileId': 'gone', 'removed': true},
            {
              'fileId': 'trashed',
              'file': {'id': 'trashed', 'trashed': true},
            },
            {'fileId': 'nofile'},
            {
              'fileId': 'dir',
              'file': {
                'id': 'dir',
                'name': 'Dossier',
                'mimeType': driveFolderMimeType,
                'parents': ['root'],
              },
            },
            {'removed': true},
          ],
          'newStartPageToken': 't2',
        },
      });

      final page = await client.listChanges(pageToken: 't');

      expect(page.changes.map((c) => (c.fileId, c.removed)), [
        ('gone', true),
        ('trashed', true),
        ('nofile', true),
        ('dir', false),
      ]);
      expect(page.changes.last.isFolder, isTrue);
      expect(page.changes.last.parentId, 'root');
      expect(page.newStartPageToken, 't2');
    });

    test('listChanges : 410 signale un jeton expiré, sans réessai', () async {
      final client = clientWith((_) async => failure(410));
      await expectLater(
        client.listChanges(pageToken: 't'),
        throwsA(isA<DriveChangeTokenExpiredException>()),
      );
      expect(requests, hasLength(1));
    });

    test('getStartPageToken : une réponse sans jeton est une erreur', () async {
      final client = clientWith((_) async => ok(<String, Object>{}));
      await expectLater(client.getStartPageToken(), throwsStateError);
    });
  });

  group('fichiers', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('drive_client_'));
    tearDown(() => tmp.deleteSync(recursive: true));

    test(
      'downloadToFile : écrit la destination sans laisser de .part',
      () async {
        final client = clientWith(
          (_) async => http.Response.bytes(
            [1, 2, 3],
            200,
            headers: const {'content-type': 'audio/wav'},
          ),
        );
        final path = '${tmp.path}/sous/son.wav';

        await client.downloadToFile(fileId: 'f', destinationPath: path);

        expect(File(path).readAsBytesSync(), [1, 2, 3]);
        expect(File('$path.part').existsSync(), isFalse);
      },
    );

    test(
      'downloadToFile : un flux coupé ne laisse ni fichier ni .part',
      () async {
        final http.Client httpClient = MockClient.streaming((_, _) async {
          Stream<List<int>> broken() async* {
            yield [1];
            throw const FormatException('coupé');
          }

          return http.StreamedResponse(
            broken(),
            200,
            headers: const {'content-type': 'audio/wav'},
          );
        });
        final client = GoogleDriveClient(
          drive.DriveApi(httpClient),
          httpClient,
        );
        final path = '${tmp.path}/son.wav';

        await expectLater(
          client.downloadToFile(fileId: 'f', destinationPath: path),
          throwsFormatException,
        );

        expect(tmp.listSync(), isEmpty);
      },
    );

    test('downloadBytes : recompose le contenu', () async {
      final client = clientWith(
        (_) async => http.Response.bytes(
          [4, 5],
          200,
          headers: const {'content-type': 'audio/wav'},
        ),
      );
      expect(await client.downloadBytes('f'), [4, 5]);
    });

    test('trashFile : un fichier déjà absent n\'est pas une erreur', () async {
      final client = clientWith((_) async => failure(404));
      await client.trashFile('f');
      expect(requests, hasLength(1));
    });

    test('trashFile : un refus de droits reste une erreur', () async {
      final client = clientWith((_) async => failure(403));
      await expectLater(client.trashFile('f'), throwsDescribed('refus'));
    });
  });

  group('dossiers par nom ou chemin', () {
    test('findFolderByRelativePath : descend segment par segment', () async {
      var call = 0;
      final client = clientWith((_) async {
        call++;
        return ok({
          'files': [
            {'id': 'd$call', 'mimeType': driveFolderMimeType},
          ],
        });
      });

      expect(await client.findFolderByRelativePath('/ A / B '), 'd2');
      expect(requests.last.url.queryParameters['q'], contains("'d1' in"));
    });

    test('findFolderByRelativePath : null sur chemin vide, segment absent ou '
        'fichier', () async {
      final empty = clientWith((_) async => ok({'files': <Object>[]}));
      expect(await empty.findFolderByRelativePath(' / '), isNull);
      expect(requests, isEmpty);
      expect(await empty.findFolderByRelativePath('A'), isNull);

      final file = clientWith(
        (_) async => ok({
          'files': [
            {'id': 'f', 'mimeType': 'audio/wav'},
          ],
        }),
      );
      expect(await file.findFolderByRelativePath('A'), isNull);
    });

    test('findFolderIdByName : suit les pages vides', () async {
      final client = paged({
        null: {'files': <Object>[], 'nextPageToken': 'p2'},
        'p2': {
          'files': [
            {'id': 'd'},
          ],
        },
      });
      expect(await client.findFolderIdByName('n'), 'd');
      expect(await client.findFolderIdByName('  '), isNull);
    });

    test('findFolderOwnerByName : null sans dossier', () async {
      final client = paged({
        null: {'files': <Object>[]},
      });
      expect(await client.findFolderOwnerByName('n'), isNull);
    });
  });

  group('traduction des erreurs', () {
    Future<Object> errorFrom(Future<http.Response> Function() answer) async {
      final client = clientWith((_) => answer());
      try {
        // `createFolder` n'est jamais rejoué : pas d'attente entre essais.
        await client.createFolder(name: 'n');
      } catch (e) {
        return e;
      }
      fail('une erreur était attendue');
    }

    Matcher described(String fragment) => isA<DriveRequestException>().having(
      (e) => e.message,
      'message',
      contains(fragment),
    );

    test('quota : 429 et 403 de débit', () async {
      final a = await errorFrom(() async => failure(429));
      final b = await errorFrom(
        () async => failure(403, 'userRateLimitExceeded'),
      );
      expect(a, described('Quota'));
      expect(b, described('Quota'));
    });

    test('réseau coupé : hors ligne', () async {
      expect(
        await errorFrom(() async => throw const SocketException('x')),
        described('connexion'),
      );
    });

    test('400 ordinaire : l\'erreur d\'API remonte telle quelle', () async {
      expect(
        await errorFrom(() async => failure(400)),
        isA<drive.DetailedApiRequestError>(),
      );
    });

    test('jeton refusé ou révoqué : DriveAuthException', () async {
      for (final error in <Exception>[
        AccessDeniedException('refusé'),
        ServerRequestFailedException(
          'invalid_grant',
          statusCode: 400,
          responseContent: null,
        ),
        ServerRequestFailedException(
          'invalid_client',
          statusCode: 401,
          responseContent: null,
        ),
      ]) {
        expect(
          await errorFrom(() async => throw error),
          isA<DriveAuthException>(),
          reason: '$error',
        );
      }
    });
  });

  test('dispose ferme le client HTTP une seule fois', () {
    final httpClient = _CountingClient();
    final client = GoogleDriveClient(drive.DriveApi(httpClient), httpClient);

    client.dispose();
    client.dispose();

    expect(httpClient.closes, 1);
  });
}

class _CountingClient extends http.BaseClient {
  int closes = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      throw UnimplementedError();

  @override
  void close() => closes++;
}
