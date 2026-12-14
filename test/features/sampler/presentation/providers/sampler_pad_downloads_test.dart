import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:stage_cue/core/database/database.dart' as db;
import 'package:stage_cue/core/sync/audio_cache_manager.dart';
import 'package:stage_cue/core/sync/drive_account_profile.dart';
import 'package:stage_cue/core/sync/drive_client.dart';
import 'package:stage_cue/core/sync/library_sync_service.dart';
import 'package:stage_cue/core/sync/snapshot_store.dart';
import 'package:stage_cue/features/sampler/data/datasources/local_library_datasource.dart';
import 'package:stage_cue/features/sampler/data/datasources/local_sound_datasource.dart';
import 'package:stage_cue/features/sampler/data/repositories/library_repository.dart';
import 'package:stage_cue/features/sampler/data/repositories/sound_repository.dart';
import 'package:stage_cue/features/sampler/domain/entities/pad.dart';
import 'package:stage_cue/features/sampler/domain/entities/sound.dart';
import 'package:stage_cue/features/sampler/domain/usecases/load_sounds_usecase.dart';
import 'package:stage_cue/features/sampler/presentation/models/pad_sound_slot.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sampler_provider.dart';

// ignore: subtype_of_sealed_class
class MockSoundRepository extends Mock implements SoundRepository {}

class MockLoadSoundsUseCase extends Mock implements LoadSoundsUseCase {}

/// Hors ligne : aucune session Drive, silencieuse ou interactive. Compte les
/// tentatives de connexion pour prouver qu'un chemin n'a pas touché au réseau.
class _OfflineAuthenticator implements DriveAuthenticator {
  int attempts = 0;

  @override
  Future<DriveClient?> connectSilently() async {
    attempts++;
    return null;
  }

  @override
  Future<DriveClient?> connect() async {
    attempts++;
    return null;
  }

  @override
  Future<void> restoreAccountProfile() async {}

  @override
  Future<void> refreshAccountProfile() async {}

  @override
  Future<void> signOut() async {}

  @override
  String? get accountEmail => null;

  @override
  DriveAccountProfile? get accountProfile => null;
}

Sound _sound(int id, {bool inLibrary = false}) => Sound(
  id: id,
  title: 'Son $id',
  filePath: '/tmp/son_$id.mp3',
  createdAt: DateTime(2026),
  libraryId: inLibrary ? 1 : null,
  relativePath: inLibrary ? 'son_$id.mp3' : null,
);

PadItem _padItem(List<Sound> sounds, {PadSoundAvailability? availability}) {
  final item = PadItem(
    pad: Pad(
      id: 1,
      boardId: 1,
      sortOrder: 0,
      createdAt: DateTime(2026),
      sounds: sounds,
    ),
  );
  if (availability != null) {
    for (var i = 0; i < item.slots.length; i++) {
      item.slots[i] = PadSoundSlot(availability: availability);
    }
  }
  return item;
}

void main() {
  late db.AppDatabase database;
  late _OfflineAuthenticator auth;
  late SamplerNotifier notifier;

  setUp(() {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    auth = _OfflineAuthenticator();
    final library = LibraryRepository(
      LocalLibraryDataSource(database),
      auth,
      LibrarySyncService(DriftSnapshotStore(database)),
      AudioCacheManager(
        availableDiskBytes: (_) async => 100 * 1024 * 1024 * 1024,
      ),
      LocalSoundDataSource(database),
    );
    notifier = SamplerNotifier(
      MockSoundRepository(),
      MockLoadSoundsUseCase(),
      null,
      library,
    );
  });

  tearDown(() async {
    await database.close();
  });

  group('downloadPadSoundAtIndex', () {
    test('refuse en Mode Spectacle sans toucher au réseau', () async {
      notifier.startLiveSession();
      final item = _padItem([_sound(1, inLibrary: true)]);

      expect(await notifier.downloadPadSoundAtIndex(item, 0), isFalse);
      expect(auth.attempts, 0);
    });

    test('refuse un index hors bornes', () async {
      final item = _padItem([_sound(1)]);

      expect(await notifier.downloadPadSoundAtIndex(item, 5), isFalse);
      expect(await notifier.downloadPadSoundAtIndex(item, -1), isFalse);
    });

    test('un format non supporté n\'est jamais retenté', () async {
      final item = _padItem([
        _sound(1, inLibrary: true),
      ], availability: PadSoundAvailability.unsupportedFormat);

      expect(await notifier.downloadPadSoundAtIndex(item, 0), isFalse);
      expect(auth.attempts, 0);
    });

    test('un fichier manquant hors bibliothèque n\'est pas retenté', () async {
      final item = _padItem([
        _sound(1),
      ], availability: PadSoundAvailability.missingFile);

      expect(await notifier.downloadPadSoundAtIndex(item, 0), isFalse);
      expect(auth.attempts, 0);
    });

    test(
      'hors ligne : le slot passe en offline et le pad est libéré',
      () async {
        final item = _padItem([_sound(1, inLibrary: true)]);

        expect(await notifier.downloadPadSoundAtIndex(item, 0), isFalse);

        expect(item.slots[0].availability, PadSoundAvailability.offline);
        expect(item.unavailabilityReason, PadUnavailabilityReason.offline);
        expect(item.downloadingSlotIndex, isNull);
        expect(item.isDownloading, isFalse);
      },
    );
  });

  group('downloadAndLoadPad', () {
    test('en Mode Spectacle ne télécharge rien', () async {
      notifier.startLiveSession();
      final item = _padItem([_sound(1, inLibrary: true)]);

      expect(await notifier.downloadAndLoadPad(item), isFalse);
      expect(auth.attempts, 0);
    });

    test('rien à télécharger : pas d\'accès réseau, raison posée', () async {
      final item = _padItem([
        _sound(1),
        _sound(2, inLibrary: true),
      ], availability: PadSoundAvailability.unsupportedFormat);

      expect(await notifier.downloadAndLoadPad(item), isFalse);

      expect(auth.attempts, 0);
      expect(
        item.unavailabilityReason,
        PadUnavailabilityReason.unsupportedFormat,
      );
    });

    test(
      'hors ligne : tous les slots à télécharger passent en offline',
      () async {
        final item = _padItem([
          _sound(1, inLibrary: true),
          _sound(2, inLibrary: true),
        ]);

        expect(await notifier.downloadAndLoadPad(item), isFalse);

        expect(
          item.slots.map((s) => s.availability),
          everyElement(PadSoundAvailability.offline),
        );
        expect(item.unavailabilityReason, PadUnavailabilityReason.offline);
        expect(item.isDownloading, isFalse);
        expect(item.downloadTotal, 0);
        expect(item.downloadDone, 0);
      },
    );

    test(
      'hors ligne : un slot en format non supporté reste tel quel',
      () async {
        final item = _padItem([_sound(1, inLibrary: true), _sound(2)]);
        item.slots[1] = PadSoundSlot(
          availability: PadSoundAvailability.unsupportedFormat,
        );

        await notifier.downloadAndLoadPad(item);

        expect(item.slots[0].availability, PadSoundAvailability.offline);
        expect(
          item.slots[1].availability,
          PadSoundAvailability.unsupportedFormat,
        );
      },
    );
  });

  group('prepareBoardForOffline', () {
    test('sans pad à préparer, ne bascule pas en préparation', () async {
      await notifier.prepareBoardForOffline();

      expect(notifier.state.isBoardPreparing, isFalse);
      expect(notifier.state.boardPrepareTotal, 0);
    });

    test('en Mode Spectacle, ne fait rien', () async {
      notifier.startLiveSession();

      await notifier.prepareBoardForOffline();

      expect(notifier.state.isBoardPreparing, isFalse);
    });
  });
}
