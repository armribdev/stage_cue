import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:stage_cue/core/sync/drive_client.dart';
import 'package:stage_cue/core/sync/google_drive_client.dart';

/// Classification `_guardRetry` (idempotent) / `_guard` (sans réessai) de chaque
/// appel du client Drive (décision 0012, `.claude/rules/sync.md`).
///
/// Le serveur factice répond 503 au premier appel puis 200. Un appel
/// idempotent doit donc être rejoué (2 requêtes, succès) ; un appel qui crée
/// une ressource ou consomme un flux ne doit **jamais** l'être (1 requête,
/// échec traduit). Un appel de plus mal classé fait rougir ce test.
void main() {
  late int calls;
  late GoogleDriveClient client;
  late Directory tmp;

  const okBody =
      '{"startPageToken":"t","id":"f1","name":"n","files":[],"drives":[],'
      '"changes":[],"newStartPageToken":"t2"}';

  setUp(() {
    calls = 0;
    tmp = Directory.systemTemp.createTempSync('guard_test');
    final http.Client httpClient = MockClient((request) async {
      calls++;
      const headers = {'content-type': 'application/json; charset=utf-8'};
      if (calls == 1) {
        return http.Response(
          '{"error":{"code":503,"message":"backend error"}}',
          503,
          headers: headers,
        );
      }
      return http.Response(okBody, 200, headers: headers);
    });
    client = GoogleDriveClient(drive.DriveApi(httpClient), httpClient);
  });

  tearDown(() => tmp.deleteSync(recursive: true));

  Stream<List<int>> data() => Stream.value(const [1, 2, 3]);

  final retried = <String, Future<Object?> Function()>{
    'listSharedDrives': () => client.listSharedDrives(),
    'listSharedWithMeFolders': () => client.listSharedWithMeFolders(),
    'listFolder': () => client.listFolder('folder'),
    'findInFolder': () => client.findInFolder(parentId: 'p', name: 'n'),
    'findInFolders': () => client.findInFolders(parentIds: ['p'], name: 'n'),
    'getStartPageToken': () => client.getStartPageToken(),
    'listChanges': () => client.listChanges(pageToken: 't'),
    'downloadBytes': () => client.downloadBytes('f1'),
    'downloadToFile': () => client.downloadToFile(
      fileId: 'f1',
      destinationPath: '${tmp.path}${Platform.pathSeparator}out.bin',
    ),
    'trashFile': () => client.trashFile('f1'),
    'getFile': () => client.getFile('f1'),
    'getFolderOwnerEmail': () => client.getFolderOwnerEmail('f1'),
    'findFolderIdByName': () => client.findFolderIdByName('n'),
    'findFolderOwnerByName': () => client.findFolderOwnerByName('n'),
  };

  final notRetried = <String, Future<Object?> Function()>{
    'createFolder': () => client.createFolder(name: 'n'),
    'uploadFile': () =>
        client.uploadFile(name: 'n', parentId: 'p', data: data(), length: 3),
    'updateFileContent': () =>
        client.updateFileContent(fileId: 'f1', data: data(), length: 3),
    'deleteFile': () => client.deleteFile('f1'),
  };

  group('appels idempotents : rejoués après une erreur transitoire', () {
    for (final entry in retried.entries) {
      test(entry.key, () async {
        await entry.value();
        expect(calls, 2, reason: '503 puis succès : un seul réessai');
      });
    }
  });

  group('appels non rejouables : jamais de réessai', () {
    for (final entry in notRetried.entries) {
      test(entry.key, () async {
        await expectLater(entry.value(), throwsA(isA<DriveRequestException>()));
        expect(
          calls,
          1,
          reason: 'rejouer enverrait un flux épuisé / dupliquerait',
        );
      });
    }
  });

  group('lecture des métadonnées : réponses définitives et quota', () {
    late int requests;

    /// Client dont les réponses sont servies dans l'ordre, la dernière étant
    /// répétée : un réessai de trop se voit au compteur.
    GoogleDriveClient clientAnswering(List<(int, String)> answers) {
      requests = 0;
      final http.Client httpClient = MockClient((request) async {
        final (status, body) =
            answers[requests < answers.length ? requests : answers.length - 1];
        requests++;
        return http.Response(
          body,
          status,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      });
      return GoogleDriveClient(drive.DriveApi(httpClient), httpClient);
    }

    String error(int code, String reason) =>
        '{"error":{"code":$code,"message":"$reason",'
        '"errors":[{"reason":"$reason","message":"$reason"}]}}';

    const ownerBody = '{"owners":[{"emailAddress":"owner@example.com"}]}';

    test('getFile : 404 rend null, sans réessai', () async {
      final c = clientAnswering([(404, error(404, 'notFound'))]);
      expect(await c.getFile('f1'), isNull);
      expect(requests, 1);
    });

    test('getFile : 403 de droits traduit, sans réessai', () async {
      final c = clientAnswering([
        (403, error(403, 'insufficientFilePermissions')),
      ]);
      await expectLater(c.getFile('f1'), throwsA(isA<DriveRequestException>()));
      expect(requests, 1);
    });

    test('getFile : 401 devient DriveAuthException, sans réessai', () async {
      final c = clientAnswering([(401, error(401, 'authError'))]);
      await expectLater(c.getFile('f1'), throwsA(isA<DriveAuthException>()));
      expect(requests, 1);
    });

    for (final (status, reason) in [
      (404, 'notFound'),
      (403, 'insufficientFilePermissions'),
    ]) {
      test('getFolderOwnerEmail : $status rend null, sans réessai', () async {
        final c = clientAnswering([(status, error(status, reason))]);
        expect(await c.getFolderOwnerEmail('f1'), isNull);
        expect(requests, 1);
      });
    }

    test('getFolderOwnerEmail : un 403 de quota est rejoué, pas lu comme '
        'un refus de droits', () async {
      final c = clientAnswering([
        (403, error(403, 'userRateLimitExceeded')),
        (200, ownerBody),
      ]);
      expect(await c.getFolderOwnerEmail('f1'), 'owner@example.com');
      expect(requests, 2);
    });

    test('findFolderOwnerByName : dossier trouvé puis propriétaire', () async {
      final c = clientAnswering([
        (200, '{"files":[{"id":"f1"}]}'),
        (200, ownerBody),
      ]);
      expect(await c.findFolderOwnerByName('n'), 'owner@example.com');
      expect(requests, 2);
    });
  });
}
