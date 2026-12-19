import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:stage_cue/core/audio/cue_audio_service.dart';
import 'package:stage_cue/core/database/database.dart' as db;
import 'package:stage_cue/core/settings/app_preferences.dart';
import 'package:stage_cue/core/sync/auto_sync_coordinator.dart';
import 'package:stage_cue/core/sync/audio_cache_manager.dart';
import 'package:stage_cue/core/sync/drive_account_profile.dart';
import 'package:stage_cue/core/sync/drive_client.dart';
import 'package:stage_cue/core/sync/library_sync_service.dart';
import 'package:stage_cue/core/theme/app_icons.dart';
import 'package:stage_cue/core/theme/app_theme.dart';
import 'package:stage_cue/core/utils/app_snackbar.dart';
import 'package:stage_cue/core/utils/app_toast_host.dart';
import 'package:stage_cue/features/sampler/data/datasources/local_library_datasource.dart';
import 'package:stage_cue/features/sampler/data/datasources/local_sound_datasource.dart';
import 'package:stage_cue/features/sampler/data/repositories/library_repository.dart';
import 'package:stage_cue/features/sampler/presentation/providers/sync_controller.dart';
import 'package:stage_cue/features/sampler/presentation/screens/settings_screen.dart';
import 'package:stage_cue/features/sampler/presentation/widgets/compact_switch.dart';

import '../../../../support/find_stroke_icon.dart';

class _MockAuthenticator extends Mock implements DriveAuthenticator {}

class _MockDriveClient extends Mock implements DriveClient {}

class _MockSyncService extends Mock implements LibrarySyncService {}

class _MockCoordinator extends Mock implements AutoSyncCoordinator {}

/// Écran Paramètres sur une vraie base en mémoire et de vraies préférences :
/// les actions qui écrivent, confirment ou délèguent la synchro. Le repository
/// est réel (plusieurs de ses actions sont des extensions, non mockables), seuls
/// l'authentification et le service de synchro sont simulés.
void main() {
  const pathChannel = MethodChannel('plugins.flutter.io/path_provider');

  late db.AppDatabase database;
  late Directory support;
  late LibraryRepository repository;
  late _MockAuthenticator authenticator;
  late _MockCoordinator coordinator;
  late SyncController syncController;
  late AppPreferences preferences;

  setUp(() {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    support = Directory.systemTemp.createTempSync('stage_cue_settings_');
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, (_) async => support.path);
    PackageInfo.setMockInitialValues(
      appName: 'Stage Cue',
      packageName: 'stage_cue',
      version: '1.2.3',
      buildNumber: '1',
      buildSignature: '',
    );
    // Pas de section « Audio » : elle énumère les sorties via media_kit.
    CueAudioService.debugOverrideSupported = false;

    authenticator = _MockAuthenticator();
    when(authenticator.connectSilently).thenAnswer((_) async => null);
    when(authenticator.restoreAccountProfile).thenAnswer((_) async {});
    when(authenticator.signOut).thenAnswer((_) async {});
    when(() => authenticator.accountProfile).thenReturn(null);
    repository = LibraryRepository(
      LocalLibraryDataSource(database),
      authenticator,
      _MockSyncService(),
      AudioCacheManager(),
      LocalSoundDataSource(database),
    );

    coordinator = _MockCoordinator();
    syncController = SyncController(repository);
    preferences = AppPreferences();
  });

  tearDown(() async {
    AppSnackBar.controller.dismissCurrent();
    CueAudioService.debugOverrideSupported = null;
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(pathChannel, null);
    syncController.dispose();
    await database.close();
    support.deleteSync(recursive: true);
  });

  /// Les E/S (base, fichiers) ne progressent que sur l'horloge réelle.
  Future<void> flush(WidgetTester tester, {int rounds = 8}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> openScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme.copyWith(
          // Police de test plus large que Manrope : le menu ⋮ déborderait.
          popupMenuTheme: const PopupMenuThemeData(
            textStyle: TextStyle(fontSize: 7),
            labelTextStyle: WidgetStatePropertyAll(TextStyle(fontSize: 7)),
          ),
        ),
        builder: (context, child) => AppToastHost(child: child!),
        home: SettingsScreen(
          database: database,
          libraryRepository: repository,
          syncController: syncController,
          autoSyncCoordinator: coordinator,
          appPreferences: preferences,
        ),
      ),
    );
    // Laisse passer le délai d'ouverture (280 ms) avant le chargement.
    await tester.pump(const Duration(milliseconds: 300));
    await flush(tester);
  }

  Future<void> tapAndFlush(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump(const Duration(milliseconds: 300));
    await flush(tester);
  }

  Future<void> addDriveLibrary(WidgetTester tester) async {
    await tester.runAsync(
      () => LocalLibraryDataSource(database).insertLibrary(
        name: 'Spectacle',
        localRootPath: '${support.path}/lib1',
        driveFolderId: 'drive1',
      ),
    );
  }

  Future<void> addWatchedFolder(WidgetTester tester) async {
    await tester.runAsync(
      () => database
          .into(database.watchedPaths)
          .insert(
            db.WatchedPathsCompanion.insert(
              path: '/musique/jdr',
              isDirectory: const Value(true),
            ),
          ),
    );
  }

  testWidgets('sans compte : sections, invitation à se connecter', (
    tester,
  ) async {
    await openScreen(tester);

    expect(find.text('DRIVE'), findsOneWidget);
    expect(find.text('ÉLÉMENTS INDEXÉS'), findsOneWidget);
    expect(find.text('Se connecter'), findsOneWidget);
    expect(find.text('Aucun dossier indexé'), findsOneWidget);
    // Build de test = debug : la maintenance remplace l'assistance.
    expect(find.text('MAINTENANCE'), findsOneWidget);
    expect(find.text('ASSISTANCE'), findsNothing);
  });

  testWidgets('les interrupteurs écrivent les préférences', (tester) async {
    await openScreen(tester);
    final switches = find.byType(CompactSwitch);

    // Ordre de la section Drive : connexion, sons de pad, nouveaux dossiers.
    await tapAndFlush(tester, switches.at(0));
    await tapAndFlush(tester, switches.at(1));
    await tapAndFlush(tester, switches.at(2));

    expect(preferences.connectivityMode, ConnectivityMode.connected);
    expect(preferences.autoDownloadPadSounds, isFalse);
    expect(preferences.autoDownloadDriveByDefault, isFalse);

    final reloaded = AppPreferences();
    await tester.runAsync(reloaded.load);
    expect(reloaded.connectivityMode, ConnectivityMode.connected);
    expect(reloaded.autoDownloadPadSounds, isFalse);
    expect(reloaded.autoDownloadDriveByDefault, isFalse);
  });

  testWidgets('le pied de section ouvre l\'état de la base', (tester) async {
    await openScreen(tester);

    await tapAndFlush(tester, find.textContaining('0 son ·'));

    expect(find.text('État de la base de données'), findsOneWidget);
    expect(find.text('Nombre total de sons'), findsOneWidget);
  });

  testWidgets('retirer un dossier local demande confirmation', (tester) async {
    await addWatchedFolder(tester);
    await openScreen(tester);
    Future<int> watchedCount() async => (await tester.runAsync(
      () => database.select(database.watchedPaths).get(),
    ))!.length;
    Future<void> askRemoval() async {
      await tapAndFlush(tester, find.byTooltip('Options'));
      await tapAndFlush(tester, find.text('Retirer').last);
      expect(find.text('Retirer l\'élément indexé'), findsOneWidget);
    }

    await askRemoval();
    await tapAndFlush(tester, find.text('Annuler'));
    expect(await watchedCount(), 1);

    await askRemoval();
    await tapAndFlush(tester, find.widgetWithText(TextButton, 'Retirer'));
    expect(await watchedCount(), 0);
    expect(find.text('Aucun dossier indexé'), findsOneWidget);
  });

  testWidgets('retirer une bibliothèque Drive relit les scènes', (
    tester,
  ) async {
    await addDriveLibrary(tester);
    var merged = 0;
    syncController.onLibraryMerged = () => merged++;
    await openScreen(tester);

    await tapAndFlush(tester, find.byTooltip('Options'));
    await tapAndFlush(tester, find.text('Retirer').last);
    await tapAndFlush(tester, find.widgetWithText(TextButton, 'Retirer'));

    expect(await tester.runAsync(repository.getLibraries), isEmpty);
    expect(find.text('Aucun dossier indexé'), findsOneWidget);
    expect(merged, 1);
  });

  for (final (name, report, message) in [
    (
      'mode hors ligne',
      const SyncPassReport(localMode: true),
      'Mode hors ligne',
    ),
    (
      'sans réseau',
      const SyncPassReport(offline: true),
      'actualisation impossible',
    ),
    (
      'session expirée',
      const SyncPassReport(authExpired: true),
      'Session Google expirée',
    ),
  ]) {
    testWidgets('actualisation, $name : la raison est annoncée', (
      tester,
    ) async {
      preferences.debugSetConnectivityMode(ConnectivityMode.connected);
      await addDriveLibrary(tester);
      when(
        () => coordinator.refreshNow(
          only: any(named: 'only'),
          onStage: any(named: 'onStage'),
          onIndexProgress: any(named: 'onIndexProgress'),
        ),
      ).thenAnswer((_) async => report);
      await openScreen(tester);

      await tapAndFlush(tester, find.byTooltip('Actualiser depuis Drive'));

      expect(find.textContaining(message), findsWidgets);
      AppSnackBar.controller.dismissCurrent();
    });
  }

  testWidgets('déconnecter le compte demande confirmation', (tester) async {
    when(() => authenticator.accountProfile).thenReturn(
      const DriveAccountProfile(
        email: 'regie@example.com',
        displayName: 'Régie',
      ),
    );
    when(
      authenticator.connectSilently,
    ).thenAnswer((_) async => _MockDriveClient());
    await openScreen(tester);
    expect(find.text('Connecté'), findsOneWidget);

    await tapAndFlush(tester, find.text('Déconnecter'));
    await tapAndFlush(tester, find.text('Annuler'));
    verifyNever(authenticator.signOut);

    await tapAndFlush(tester, find.text('Déconnecter'));
    await tapAndFlush(
      tester,
      find.widgetWithText(TextButton, 'Déconnecter').last,
    );
    verify(authenticator.signOut).called(1);
  });

  testWidgets('ajouter un dossier propose les sources', (tester) async {
    await openScreen(tester);

    await tapAndFlush(tester, find.byTooltip('Ajouter un dossier'));

    expect(find.text('Ajouter un dossier'), findsOneWidget);
    expect(findStrokeIcon(AppIcons.close), findsWidgets);
  });
}
