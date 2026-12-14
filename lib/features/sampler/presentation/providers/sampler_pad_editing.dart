part of 'sampler_provider.dart';

/// Édition des pads (réglages, volume, layout, undo, ajout/retrait).
/// Méthodes de [SamplerNotifier] extraites via extension dans le même `part`.

extension SamplerPadEditing on SamplerNotifier {
  Future<void> updatePadItemSettings(
    PadItem padItem, {
    Color? buttonColor,
    bool updateColor = false,
    String? displayName,
    bool updateDisplayName = false,
    PadPlayMode? playMode,
  }) async {
    var hasChanged = false;
    String? nextName = padItem.pad.name;
    int? nextColor = padItem.pad.colorValue;
    PadPlayMode? nextPlayMode;

    if (updateColor) {
      nextColor = buttonColor?.toARGB32();
      hasChanged = true;
    }
    if (updateDisplayName) {
      final trimmed = displayName?.trim();
      nextName = (trimmed == null || trimmed.isEmpty) ? null : trimmed;
      if (nextName != padItem.pad.name) hasChanged = true;
    }
    if (playMode != null && playMode != padItem.pad.playMode) {
      nextPlayMode = playMode;
      hasChanged = true;
    }

    if (!hasChanged) return;

    padItem.pad = padItem.pad.copyWith(
      name: nextName,
      clearName: updateDisplayName && nextName == null,
      colorValue: nextColor,
      clearColor: updateColor && nextColor == null,
      playMode: nextPlayMode,
    );
    _notify();

    await _repository.updatePadSettings(
      padId: padItem.pad.id,
      name: nextName,
      updateName: updateDisplayName,
      colorValue: updateColor ? nextColor : null,
      updateColor: updateColor,
      playMode: nextPlayMode,
    );
  }

  /// Touche (`LogicalKeyboardKey.keyId`) qui déclenche [padId] dans la scène
  /// affichée, ou `null`. Sa place dans la vue clavier (décision 0054).
  int? hotkeyForPad(int padId) {
    for (final item in _state.pads) {
      if (item.pad.id == padId) return item.pad.hotkey;
    }
    return null;
  }

  /// Pose, change ou retire (`null`) la touche de plusieurs pads d'un coup :
  /// une seule mise à jour de l'état et une seule écriture, jamais un état
  /// intermédiaire où deux pads partageraient une touche (échange, décision
  /// 0050). Ignore les pads absents de la scène affichée et les changements
  /// sans effet.
  Future<void> setPadHotkeys(Map<int, int?> changes) async {
    final byId = {for (final item in _state.pads) item.pad.id: item};
    final effective = <int, int?>{
      for (final entry in changes.entries)
        if (byId[entry.key] case final item?)
          if (item.pad.hotkey != entry.value) entry.key: entry.value,
    };
    if (effective.isEmpty) return;
    for (final entry in effective.entries) {
      final item = byId[entry.key]!;
      item.pad = item.pad.copyWith(
        hotkey: entry.value,
        clearHotkey: entry.value == null,
      );
    }
    _notify();
    await _repository.setPadHotkeys(effective);
  }

  /// Pose, change ou retire (`null`) la cellule de plusieurs pads dans la vue
  /// « Libre » : une seule mise à jour de l'état et une seule écriture, jamais
  /// un état intermédiaire où deux pads partageraient une cellule (échange,
  /// décision 0055). Ignore les pads absents de la scène affichée et les
  /// changements sans effet.
  Future<void> setPadFreePlaces(Map<int, FreeCell?> changes) async {
    final byId = {for (final item in _state.pads) item.pad.id: item};
    final effective = <int, FreeCell?>{
      for (final entry in changes.entries)
        if (byId[entry.key] case final item?)
          if (item.pad.freeCell != entry.value) entry.key: entry.value,
    };
    if (effective.isEmpty) return;
    for (final entry in effective.entries) {
      final item = byId[entry.key]!;
      item.pad = item.pad.copyWith(
        freeCell: entry.value,
        clearFreeCell: entry.value == null,
      );
    }
    _notify();
    await _repository.setPadFreePlaces(effective);
  }

  Future<void> updatePadRowIndex(int padId, int newRowIndex) async {
    await _repository.updatePadRowIndex(padId, newRowIndex);
    await loadSounds(silent: true);
  }

  Future<void> movePadToPosition(
    int padId,
    int targetRowIndex,
    int insertionPosition,
  ) async {
    final boardId = _activeBoardId;
    if (boardId == null) return;

    final drafts = _state.pads
        .where((item) => item.isDraft)
        .toList(growable: false);

    final byRow = <int, List<PadItem>>{};
    for (final p in _state.pads) {
      if (p.isDraft) continue;
      (byRow[p.pad.rowIndex] ??= []).add(p);
    }
    for (final list in byRow.values) {
      list.sort((a, b) => a.pad.sortOrder.compareTo(b.pad.sortOrder));
    }

    int? sourceRowIndex;
    var sourceIndexInRow = -1;
    for (final entry in byRow.entries) {
      final idx = entry.value.indexWhere((p) => p.pad.id == padId);
      if (idx != -1) {
        sourceRowIndex = entry.key;
        sourceIndexInRow = idx;
        break;
      }
    }
    if (sourceRowIndex == null) return;

    final moved = byRow[sourceRowIndex]!.removeAt(sourceIndexInRow);
    final targetList = byRow[targetRowIndex] ?? <PadItem>[];
    final clampedPos = insertionPosition.clamp(0, targetList.length);

    targetList.insert(clampedPos, moved);
    byRow[targetRowIndex] = targetList;

    final allRows = byRow.keys.toList()..sort();
    final layout = <({int padId, int rowIndex, int sortOrder})>[];
    final newPadItems = <PadItem>[];
    var globalSort = 0;
    for (final rowIdx in allRows) {
      for (final item in byRow[rowIdx]!) {
        item.pad = item.pad.copyWith(rowIndex: rowIdx, sortOrder: globalSort);
        layout.add((
          padId: item.pad.id,
          rowIndex: rowIdx,
          sortOrder: globalSort,
        ));
        newPadItems.add(item);
        globalSort++;
      }
    }

    _state = _state.copyWith(pads: [...newPadItems, ...drafts]);
    _notify();

    try {
      await _repository.applyPadsLayout(boardId, layout);
    } catch (e) {
      AppLog.warn('Déplacement du pad échoué (plateau rechargé) : $e');
      await loadSounds();
    }
  }

  Future<bool> removeSound(PadItem padItem) async {
    if (padItem.isDraft) {
      cancelDraftPad(padItem.pad.id);
      return true;
    }

    final currentBoardId = _activeBoardId;
    if (currentBoardId == null) return false;

    final previousIndex = _state.pads.indexOf(padItem);
    if (previousIndex < 0) return false;

    if (_removePadUseCase != null) {
      try {
        await _removePadUseCase(padItem.pad.id);
      } catch (e) {
        AppLog.warn('Retrait du pad échoué : $e');
        _state = _state.copyWith(error: 'Impossible de retirer ce pad.');
        _notify();
        return false;
      }
    }

    _lastRemovedPad = _RemovedPadSnapshot(
      boardId: currentBoardId,
      pad: padItem.pad,
      index: previousIndex,
    );
    if (padItem.isPlaying) {
      try {
        await padItem.currentPlayer?.stop();
      } catch (e) {
        AppLog.warn('Arrêt du pad retiré échoué (retrait poursuivi) : $e');
      }
    }
    padItem.dispose();

    final remainingPads = _state.pads.where((p) => p != padItem).toList();
    _syncMultipadNumbers(remainingPads);
    _state = _state.copyWith(pads: remainingPads, error: null);
    _syncVoicesWithPads();
    _notify();
    return true;
  }

  Future<int?> undoLastRemoval() async {
    final snapshot = _lastRemovedPad;
    final currentBoardId = _activeBoardId;
    if (snapshot == null || currentBoardId == null) return null;
    if (snapshot.boardId != currentBoardId) return null;

    try {
      await _repository.createPadWithSettings(
        boardId: snapshot.boardId,
        soundIds: snapshot.pad.sounds.map((s) => s.id).toList(),
        name: snapshot.pad.name,
        colorValue: snapshot.pad.colorValue,
        playMode: snapshot.pad.playMode,
        sortOrder: snapshot.index,
      );

      _lastRemovedPad = null;
      await loadSounds(boardId: snapshot.boardId);
      _state = _state.copyWith(error: null);
      _notify();

      final restored = _state.pads
          .where((p) => p.pad.sortOrder == snapshot.index)
          .firstOrNull;
      return restored?.pad.id;
    } catch (e) {
      AppLog.warn('Annulation de suppression échouée : $e');
      _state = _state.copyWith(
        error: 'Impossible d\'annuler la suppression du pad.',
      );
      _notify();
      return null;
    }
  }

  void _applySoundAddedToPad(
    PadItem padItem,
    Sound sound, {
    bool notify = true,
  }) {
    if (padItem.pad.sounds.any((s) => s.id == sound.id)) return;
    padItem.pad = padItem.pad.copyWith(sounds: [...padItem.pad.sounds, sound]);
    padItem.syncSlotCount();
    _finalizePadAvailability(padItem);
    _syncMultipadNumbers(_state.pads);
    if (!notify) return;
    _notifyPad(padItem);
    _notify();
  }

  void _applySoundRemovedFromPad(PadItem padItem, int soundId) {
    final index = padItem.pad.sounds.indexWhere((s) => s.id == soundId);
    if (index < 0) return;
    final sounds = List<Sound>.from(padItem.pad.sounds)..removeAt(index);
    padItem.pad = padItem.pad.copyWith(sounds: sounds);
    if (index < padItem.slots.length) {
      padItem.slots.removeAt(index).dispose();
    }
    padItem.syncSlotCount();
    _finalizePadAvailability(padItem);
    _syncMultipadNumbers(_state.pads);
    _notifyPad(padItem);
    _notify();
  }

  Future<void> _reloadPadPlayersInBackground(PadItem padItem) async {
    await _loadPlayersForPadSafe(padItem, padItem.pad);
    _notify();
  }

  Future<void> addSoundToPad(int padId, int soundId) async {
    final padItem = findPadItemById(padId);
    if (padItem == null) return;

    await _repository.addSoundToPad(padId, soundId);

    final sound = await _repository.getSoundById(soundId);
    if (sound == null) return;

    _applySoundAddedToPad(padItem, sound, notify: false);
    final slotIndex = padItem.pad.sounds.length - 1;
    await _probeSlotAtIndex(padItem, slotIndex);
    _finalizePadAvailability(padItem);
    _notifyPadAndBoard(padItem);
    unawaited(_reloadPadPlayersInBackground(padItem));
    _maybeAutoDownloadPadSound(padItem, slotIndex);
  }

  void _maybeAutoDownloadPadSound(PadItem padItem, int slotIndex) {
    if (_appPreferences?.autoDownloadPadSounds != true) return;
    if (_libraryRepository == null) return;
    if (slotIndex < 0 || slotIndex >= padItem.slots.length) return;
    final slot = padItem.slots[slotIndex];
    if (slot.isReady) return;
    if (slot.availability == PadSoundAvailability.unsupportedFormat) return;
    if (slot.availability == PadSoundAvailability.missingFile &&
        !_isRetryableMissingLibrarySound(padItem.pad.sounds[slotIndex])) {
      return;
    }
    unawaited(
      downloadPadSoundAtIndex(padItem, slotIndex).catchError((_) => false),
    );
  }

  void _maybeAutoDownloadPad(PadItem padItem) {
    if (_appPreferences?.autoDownloadPadSounds != true) return;
    if (_libraryRepository == null) return;
    if (padItem.pendingDownloadCount == 0) return;
    unawaited(downloadAndLoadPad(padItem).catchError((_) => false));
  }

  /// Déplace un son d'un pad (index final [newIndex]) : l'ordre change tout de
  /// suite à l'écran, puis s'écrit en base ; en cas d'échec, on recharge.
  Future<void> reorderPadSounds(int padId, int oldIndex, int newIndex) async {
    final padItem = findPadItemById(padId);
    if (padItem == null) return;
    final count = padItem.pad.sounds.length;
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        newIndex < 0 ||
        oldIndex >= count ||
        newIndex >= count) {
      return;
    }

    padItem.moveSound(oldIndex, newIndex);
    _notifyPad(padItem);
    _notify();

    if (padItem.isDraft) return;
    try {
      await _repository.reorderPadSounds(padId, [
        for (final sound in padItem.pad.sounds) sound.id,
      ]);
    } catch (e) {
      AppLog.warn('Réorganisation des sons du pad échouée (rechargé) : $e');
      await loadSounds();
    }
  }

  Future<void> removeSoundFromPad(int padId, int soundId) async {
    final padItem = findPadItemById(padId);
    if (padItem == null) return;
    if (padItem.pad.sounds.length <= 1) {
      await removeSound(padItem);
    } else {
      await _repository.removeSoundFromPad(padId, soundId);
      _applySoundRemovedFromPad(padItem, soundId);
    }
  }
}
