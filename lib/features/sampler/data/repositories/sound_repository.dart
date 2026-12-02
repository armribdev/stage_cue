import 'dart:io';
import '../../../../core/audio/waveform_extractor.dart';
import '../../domain/entities/board_view.dart';
import '../../domain/entities/free_grid.dart';
import '../../domain/entities/pad.dart';
import '../../domain/entities/saved_multipad.dart';
import '../../domain/entities/sound.dart';
import '../../domain/entities/sound_board.dart';
import '../../domain/entities/watched_path.dart';
import '../../../../core/platform/saf_directory_bridge.dart';
import '../../../../core/utils/title_tag_matcher.dart';
import '../datasources/local_sound_datasource.dart';
import '../datasources/local_tag_datasource.dart';
import '../models/indexing_progress.dart';
import '../../../../core/database/database.dart' as db;
import '../../domain/entities/tag_category_with_tags.dart';
import '../../domain/entities/sound_auto_tag.dart';
import '../../domain/entities/tag_item.dart';

class SoundRepository {
  final LocalSoundDataSource _soundDataSource;
  final LocalWatchedPathDataSource _watchedPathDataSource;
  final LocalSoundBoardDataSource _soundBoardDataSource;
  final LocalTagDataSource _tagDataSource;
  final LocalPadDataSource _padDataSource;
  final LocalSavedMultipadDataSource _savedMultipadDataSource;

  SoundRepository(
    this._soundDataSource,
    this._watchedPathDataSource,
    this._soundBoardDataSource,
    this._tagDataSource,
    this._padDataSource,
    this._savedMultipadDataSource,
  );

  factory SoundRepository.fromDatabase(db.AppDatabase database) {
    final soundDataSource = LocalSoundDataSource(database);
    final watchedPathDataSource = LocalWatchedPathDataSource(database);
    final soundBoardDataSource = LocalSoundBoardDataSource(database);
    final tagDataSource = LocalTagDataSource(database);
    final padDataSource = LocalPadDataSource(database);
    final savedMultipadDataSource = LocalSavedMultipadDataSource(database);
    return SoundRepository(
      soundDataSource,
      watchedPathDataSource,
      soundBoardDataSource,
      tagDataSource,
      padDataSource,
      savedMultipadDataSource,
    );
  }

  // ── Sons ──────────────────────────────────────────────────────────────────

  Future<List<Sound>> getAllSounds() async {
    return await _soundDataSource.getAllSounds();
  }

  Future<Sound?> getSoundById(int id) async {
    return await _soundDataSource.getSoundById(id);
  }

  /// Ids des sons visibles par une bibliothèque (VUE PARTAGÉE) — pour scoper le
  /// picker d'un board Drive aux sons de ses dossiers, recouvrements compris.
  Future<Set<int>> getSoundIdsVisibleToLibrary(int libraryId) async {
    return await _soundDataSource.getSoundIdsVisibleToLibrary(libraryId);
  }

  Future<void> indexAudioFile(File file) async {
    await _soundDataSource.indexAudioFile(file);
  }

  Future<int> indexDirectory(
    Directory directory, {
    void Function(IndexingProgress)? onProgress,
  }) async {
    return await _soundDataSource.indexDirectory(
      directory,
      onProgress: onProgress,
    );
  }

  Future<int> scanAllWatchedPaths() async {
    return await _watchedPathDataSource.scanAllWatchedPaths(_soundDataSource);
  }

  Future<void> deleteSound(int id) async {
    await _soundDataSource.deleteSound(id);
  }

  /// Change le type d'un son (corrige l'auto-détection par durée).
  Future<void> updateSoundType(int id, SoundType type) async {
    await _soundDataSource.updateSoundType(id, type);
  }

  /// Persiste l'issue d'une extraction waveform (enveloppe réussie ou marqueur
  /// de génération d'échec pour ne pas re-sonder en boucle un format refusé).
  /// Une première enveloppe écrit aussi le gain « auto » mesuré sur [file].
  Future<void> persistWaveformProbe(
    int id,
    WaveformProbe probe, {
    required File file,
  }) async {
    await _soundDataSource.persistWaveformProbe(id, probe, file: file);
  }

  Future<void> setSoundFavorite(int id, bool isFavorite) async {
    await _soundDataSource.setFavorite(id, isFavorite);
  }

  /// Enregistre l'instant de dernière lecture d'un son (tri par récence).
  Future<void> markSoundPlayed(int id) async {
    await _soundDataSource.markPlayed(id);
  }

  /// Marque des sons comme « traités » sans les modifier (validation en masse).
  Future<void> markSoundsProcessed(Iterable<int> ids) async {
    await _soundDataSource.markSoundsProcessed(ids);
  }

  /// Met à jour les réglages globaux d'un son (hors contexte de board).
  Future<void> updateSoundSettings({
    required int id,
    int? colorValue,
    bool updateColor = false,
    String? displayName,
    bool updateDisplayName = false,
    double? gain,
    bool gainMeasured = false,
    int? startOffsetMs,
    bool? isProcessed,
  }) async {
    await _soundDataSource.updateSoundSettings(
      id: id,
      colorValue: colorValue,
      updateColor: updateColor,
      displayName: displayName,
      updateDisplayName: updateDisplayName,
      gain: gain,
      gainMeasured: gainMeasured,
      startOffsetMs: startOffsetMs,
      isProcessed: isProcessed,
    );
  }

  // ── Chemins surveillés ────────────────────────────────────────────────────

  Future<List<WatchedPath>> getAllWatchedPaths() async {
    return await _watchedPathDataSource.getAllWatchedPaths();
  }

  Future<({int id, int newSoundCount})> addWatchedPath(
    WatchedPath watchedPath, {
    void Function(IndexingProgress)? onProgress,
    void Function()? onInserted,
  }) async {
    final id = await _watchedPathDataSource.insertWatchedPath(watchedPath);
    onInserted?.call();
    if (!watchedPath.isDirectory) {
      throw ArgumentError(
        'Seuls les dossiers peuvent être indexés : ${watchedPath.path}',
      );
    }

    var newSoundCount = 0;
    try {
      if (SafDirectoryBridge.isSafTreeUri(watchedPath.path)) {
        newSoundCount = await _soundDataSource.indexContentTree(
          watchedPath.path,
          watchedPathId: id,
          onProgress: onProgress,
        );
      } else {
        newSoundCount = await _soundDataSource.indexDirectory(
          Directory(watchedPath.path),
          onProgress: onProgress,
        );
      }
    } catch (e) {
      onProgress?.call(
        IndexingProgress(
          path: watchedPath.path,
          current: 0,
          total: 0,
          isComplete: true,
          error: e.toString(),
        ),
      );
    }
    return (id: id, newSoundCount: newSoundCount);
  }

  Future<void> updateWatchedPathAccount({
    required int id,
    String? accountEmail,
    String? driveFileId,
  }) async {
    await _watchedPathDataSource.updateWatchedPathAccount(
      id: id,
      accountEmail: accountEmail,
      driveFileId: driveFileId,
    );
  }

  Future<void> removeWatchedPath(WatchedPath watchedPath) async {
    await _watchedPathDataSource.deleteWatchedPath(watchedPath.id);
    await _soundDataSource.deleteSoundsForWatchedPath(
      path: watchedPath.path,
      watchedPathId: watchedPath.id,
      isDirectory: watchedPath.isDirectory,
    );
  }

  // ── Boards ────────────────────────────────────────────────────────────────

  Future<List<SoundBoard>> getSoundBoards() async {
    return await _soundBoardDataSource.getAllBoards();
  }

  Future<int> createSoundBoard(
    String name, {
    int? color,
    int? libraryId,
    List<BoardView> views = const [BoardView.grid],
    int freeCols = kFreeGridDefaultCols,
    int freeRows = kFreeGridDefaultRows,
  }) async {
    return await _soundBoardDataSource.createBoard(
      name,
      color: color,
      libraryId: libraryId,
      views: views,
      freeCols: freeCols,
      freeRows: freeRows,
    );
  }

  Future<void> setFreeGridSize(int boardId, int cols, int rows) =>
      _soundBoardDataSource.setFreeGridSize(boardId, cols, rows);

  Future<List<BoardView>> addBoardView(int boardId, BoardView view) =>
      _soundBoardDataSource.addView(boardId, view);

  Future<void> renameSoundBoard(int boardId, String name) async {
    await _soundBoardDataSource.renameBoard(boardId, name);
  }

  Future<void> deleteSoundBoard(int boardId) async {
    await _soundBoardDataSource.deleteBoard(boardId);
  }

  // ── Pads ──────────────────────────────────────────────────────────────────

  Future<List<Pad>> getBoardPads(int boardId) async {
    return await _padDataSource.getBoardPads(boardId);
  }

  Future<int> createPad(int boardId, int soundId) async {
    return await _padDataSource.createPad(boardId, soundId);
  }

  /// Crée un pad avec réglages complets (utilisé pour l'annulation de suppression).
  Future<int> createPadWithSettings({
    required int boardId,
    required List<int> soundIds,
    String? name,
    int? colorValue,
    PadPlayMode playMode = PadPlayMode.random,
    int? sortOrder,
    int rowIndex = 0,
  }) async {
    return await _padDataSource.createPadWithSettings(
      boardId: boardId,
      soundIds: soundIds,
      name: name,
      colorValue: colorValue,
      playMode: playMode,
      sortOrder: sortOrder,
      rowIndex: rowIndex,
    );
  }

  Future<void> deletePad(int padId) async {
    await _padDataSource.deletePad(padId);
  }

  Future<void> addSoundToPad(int padId, int soundId) async {
    await _padDataSource.addSoundToPad(padId, soundId);
  }

  /// Nombre de pads, toutes scènes confondues, qui jouent [soundId] — pour
  /// avertir avant de supprimer le son.
  Future<int> countPadsUsingSound(int soundId) =>
      _padDataSource.countPadsUsingSound(soundId);

  Future<void> removeSoundFromPad(int padId, int soundId) async {
    await _padDataSource.removeSoundFromPad(padId, soundId);
  }

  Future<void> reorderPadSounds(int padId, List<int> soundIdsInOrder) async {
    await _padDataSource.reorderPadSounds(padId, soundIdsInOrder);
  }

  Future<void> reorderBoardPads(int boardId, List<int> padIdsInOrder) async {
    await _padDataSource.reorderBoardPads(boardId, padIdsInOrder);
  }

  Future<void> applyPadsLayout(
    int boardId,
    List<({int padId, int rowIndex, int sortOrder})> layout,
  ) async {
    await _padDataSource.applyPadsLayout(boardId, layout);
  }

  Future<void> updatePadSettings({
    required int padId,
    String? name,
    bool updateName = false,
    int? colorValue,
    bool updateColor = false,
    PadPlayMode? playMode,
  }) async {
    await _padDataSource.updatePadSettings(
      padId: padId,
      name: name,
      updateName: updateName,
      colorValue: colorValue,
      updateColor: updateColor,
      playMode: playMode,
    );
  }

  Future<void> updatePadRowIndex(int padId, int newRowIndex) async {
    await _padDataSource.updatePadRowIndex(padId, newRowIndex);
  }

  Future<void> duplicatePads(int sourceBoardId, int targetBoardId) async {
    await _padDataSource.duplicatePads(sourceBoardId, targetBoardId);
  }

  Future<void> setPadHotkeys(Map<int, int?> changes) =>
      _padDataSource.setPadHotkeys(changes);

  Future<void> setPadFreePlaces(Map<int, FreeCell?> changes) =>
      _padDataSource.setPadFreePlaces(changes);

  Future<void> importLegacyPadHotkeys(Map<int, int> legacy) =>
      _padDataSource.importLegacyHotkeys(legacy);

  // ── Multipads enregistrés ─────────────────────────────────────────────────

  Future<List<SavedMultipad>> getSavedMultipads() =>
      _savedMultipadDataSource.getAll();

  /// Enregistre le multipad [pad] dans la bibliothèque sous [name] : copie de
  /// ses sons (ordre compris), de sa couleur et de son mode de lecture.
  ///
  /// Le modèle prend la bibliothèque du plateau du pad : c'est elle qui le
  /// synchronise (un plateau local donne un modèle local).
  Future<int> saveMultipad(Pad pad, {required String name}) async =>
      _savedMultipadDataSource.create(
        name: name,
        soundIds: [for (final sound in pad.sounds) sound.id],
        colorValue: pad.colorValue,
        playMode: pad.playMode,
        libraryId: await _savedMultipadDataSource.libraryIdOfBoard(pad.boardId),
      );

  Future<void> updateSavedMultipad(
    int id, {
    String? name,
    int? colorValue,
    bool clearColor = false,
    PadPlayMode? playMode,
    List<int>? soundIds,
  }) => _savedMultipadDataSource.update(
    id,
    name: name,
    colorValue: colorValue,
    clearColor: clearColor,
    playMode: playMode,
    soundIds: soundIds,
  );

  Future<void> deleteSavedMultipad(int id) =>
      _savedMultipadDataSource.delete(id);

  Future<void> markSavedMultipadPlayed(int id) =>
      _savedMultipadDataSource.markPlayed(id);

  Future<Set<int>> getSoundIdsInBoard(int boardId) async {
    return await _padDataSource.getSoundIdsInBoard(boardId);
  }

  Future<Map<int, int>> getSoundIdToFirstPadIdInBoard(int boardId) async {
    return await _padDataSource.getSoundIdToFirstPadIdInBoard(boardId);
  }

  // ── Tags ──────────────────────────────────────────────────────────────────

  Future<List<TagCategoryWithTags>> getTagCatalog() async {
    return await _tagDataSource.getCatalog();
  }

  Future<List<TagItem>> getTagsForSound(int soundId) async {
    return await _tagDataSource.getTagsForSound(soundId);
  }

  /// Suggestions de l'IA pour un son, de la plus à la moins confiante.
  Future<List<SoundAutoTag>> getAutoTagsForSound(int soundId) async {
    return await _tagDataSource.getAutoTagsForSound(soundId);
  }

  /// Tags de tous les sons en une requête (index de recherche).
  Future<Map<int, List<TagItem>>> getTagsForAllSounds() async {
    return await _tagDataSource.getTagsForAllSounds();
  }

  Future<void> setTagsForSound(int soundId, List<int> tagIds) async {
    await _tagDataSource.setTagsForSound(soundId, tagIds);
  }

  /// Noms et alias de chaque tag, pour déduire des tags d'un titre.
  Future<List<TagVocabularyEntry>> getTagVocabulary() async {
    return await _tagDataSource.getTagVocabulary();
  }

  /// Ajout (jamais un remplacement) de tags à des sons non traités.
  Future<({int sounds, int tags})> addTagsToUnprocessedSounds(
    Map<int, Set<int>> tagIdsBySound,
  ) async {
    return await _tagDataSource.addTagsToUnprocessedSounds(tagIdsBySound);
  }

  Future<Set<int>> findSoundIdsByTagQuery(String query) async {
    return await _tagDataSource.findSoundIdsByTagQuery(query);
  }
}
