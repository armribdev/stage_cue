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
}
