// ignore_for_file: invalid_use_of_protected_member
// `setState` est appelé depuis une extension du State (mêmes appels qu'avant le
// découpage en `part`) : l'avertissement ne vise pas un vrai mauvais usage.

part of '../sound_picker_overlay.dart';

/// Liste des résultats : lignes, sous-titres, actions de fin de ligne.
/// Méthodes de [_SoundPickerOverlayState] extraites via extension dans le même `part`.
extension _SoundPickerResults on _SoundPickerOverlayState {
  Widget _buildResults(
    ColorScheme scheme,
    List<Sound> shown,
    int selectedIndex,
  ) {
    if (_loading || _awaitingLocalIds) {
      return _buildLoadingSkeleton();
    }

    final multipads = _multipadResults;
    if (shown.isEmpty && multipads.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Text(
            _emptyMessage,
            textAlign: TextAlign.center,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isBrowseMode)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: Text(
              'FAVORIS & RÉCENTS',
              style: AppTextStyles.sectionLabel(context),
            ),
          ),
        Expanded(
          child: ClipRect(
            child: ListView.builder(
              controller: _scrollController,
              itemExtent: _itemExtent,
              padding: EdgeInsets.zero,
              itemCount: multipads.length + shown.length,
              // Multipads enregistrés d'abord ; l'indice de ligne reste global
              // (sélection, clés, survol), celui du son en est décalé.
              itemBuilder: (context, index) => index < multipads.length
                  ? _buildSavedMultipadItem(
                      multipads[index],
                      index,
                      index == selectedIndex,
                      scheme,
                    )
                  : _buildItem(
                      shown[index - multipads.length],
                      index,
                      index == selectedIndex,
                      scheme,
                    ),
            ),
          ),
        ),
      ],
    );
  }

  /// Placeholders animés qui épousent la forme des items de résultat
  /// (icône + titre + sous-titre + bouton d'action) le temps du chargement.
  Widget _buildLoadingSkeleton() {
    return Skeleton(
      child: ListView.builder(
        itemExtent: _itemExtent,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 7,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const SkeletonBox(width: 24, height: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(widthFactor: index.isEven ? 0.7 : 0.5),
                    const SizedBox(height: 7),
                    SkeletonLine(
                      widthFactor: index.isEven ? 0.3 : 0.4,
                      height: 10,
                      intensity: 0.75,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const SkeletonBox(
                width: _actionButtonSize,
                height: _actionButtonSize,
                shape: BoxShape.circle,
                intensity: 0.8,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(
    Sound sound,
    int index,
    bool isSelected,
    ColorScheme scheme,
  ) {
    final onAir =
        (_isMusicPicker && _isMusicOnAir(sound)) ||
        (_isAmbiancePicker && _isAmbianceOnAir(sound));
    final queued = _isMusicPicker && _isMusicQueued(sound);
    final onPad = _isPadPicker && _padSoundIds.contains(sound.id);
    final inBoard = _isLibrary && _isMusicOnBoard(sound);
    final variantMode = _padVariantMode;
    // Polyphonie : plusieurs variantes du pad peuvent jouer en même temps, donc
    // on regarde l'état du lecteur de CE slot plutôt que le seul index le plus
    // récemment déclenché (`currentSoundIndex`, qui ne reflète que le dernier).
    final isCurrentVariant =
        variantMode != null &&
        index < variantMode.padItem.slots.length &&
        (variantMode.padItem.slots[index].player?.isPlaying ?? false);
    final tags = _soundTags[sound.id] ?? const <TagItem>[];

    // Son affiché dans le volet d'édition (mode gestion scindé).
    final isEditing = _isSplitLayout && _editingSound?.id == sound.id;

    Color? bgColor;
    if (onAir || queued || isCurrentVariant || isEditing) {
      bgColor = scheme.primaryContainer.withValues(
        alpha: isSelected ? 0.55 : 0.35,
      );
    } else if (isSelected) {
      bgColor = scheme.primary.withValues(alpha: 0.10);
    }

    return Material(
      key: _itemKey(index),
      color: bgColor ?? Colors.transparent,
      child: _hoverSelectable(
        index,
        InkWell(
          canRequestFocus: false,
          hoverColor: _hoverMovesSelection ? Colors.transparent : null,
          onTap: () {
            setState(() => _selectedIndex = index);
            switch (widget.mode) {
              case QuickSearchMode():
                // Mode Spectacle : un clic ne fait que sélectionner (un clic de
                // trop ne doit pas sortir en salle) ; Entrée joue la sélection.
                if (!widget.notifier.isLiveSessionActive) {
                  unawaited(_playQuickSearchSound(sound));
                }
              case MusicPickerMode(playNow: true):
                unawaited(_playMusicNow(sound));
              case MusicPickerMode():
                unawaited(_enqueueMusic(sound));
              case AmbiancePickerMode():
                unawaited(_playAmbianceNow(sound));
              case PadPickerMode():
                unawaited(_togglePadSound(sound));
              case LibraryMode():
                unawaited(_prepareAndClose(sound));
              case ManageMode():
                unawaited(_handleManageTap(sound));
              case PadVariantMode(padItem: final padItem):
                _playPadVariant(padItem, index);
            }
          },
          child: Container(
            // Accent de 2 px sur les sons à traiter (transparent sinon, pour ne
            // pas décaler les lignes) : se repère d'un coup d'œil en défilant.
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(
                  width: 2,
                  color: _isManage && !sound.isProcessed
                      ? scheme.primary
                      : Colors.transparent,
                ),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(14, 0, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SoundTypeAvatar(
                  type: sound.type,
                  colorValue: sound.colorValue,
                  radius: 14,
                  iconSize: 16,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: ScrollingTextSpan(
                              animate: isSelected,
                              span: buildHighlightedSpan(
                                sound.displayName,
                                _highlightTokens,
                              ),
                            ),
                          ),
                          // Favori : l'étoile suit directement le titre.
                          if (_isQuickSearch && sound.isFavorite) ...[
                            const SizedBox(width: 6),
                            StrokeIcon(
                              AppIcons.favorite,
                              size: 16,
                              color: scheme.primary,
                              filled: true,
                            ),
                          ],
                        ],
                      ),
                      _buildSubtitle(
                        sound,
                        scheme,
                        onAir: onAir,
                        queued: queued,
                        inBoard: inBoard,
                        isCurrentVariant: isCurrentVariant,
                      ),
                      if (tags.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        _buildTagRow(tags),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildTrailing(
                  sound,
                  scheme,
                  onAir: onAir,
                  queued: queued,
                  onPad: onPad,
                  inBoard: inBoard,
                  isCurrentVariant: isCurrentVariant,
                  index: index,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// `true` quand un mouvement de souris déplace la sélection : le survol et la
  /// sélection clavier ne forment alors qu'une seule surbrillance. Pas en Mode
  /// Spectacle, où un coup de souris involontaire ne doit pas changer la ligne
  /// que jouerait Entrée (le survol reste alors celui, discret, du thème).
  bool get _hoverMovesSelection => !widget.notifier.isLiveSessionActive;

  /// `onHover` (mouvement) et non `onEnter` : une ligne qui défile sous une
  /// souris immobile (flèches) ne doit pas voler la sélection.
  Widget _hoverSelectable(int index, Widget child) {
    if (!_hoverMovesSelection) return child;
    return MouseRegion(
      onHover: (_) {
        if (_selectedIndex != index) setState(() => _selectedIndex = index);
      },
      child: child,
    );
  }

  /// Ligne d'un multipad enregistré (décision 0051) : même gabarit qu'un son
  /// (avatar du type commun, nom surligné), sous-titre « Multipad · N sons » et
  /// un ▶ d'aperçu et le ⧉ de fin de ligne qui pose une copie sur le plateau.
  /// Un clic joue en recherche-éclair (selon le mode de lecture du modèle),
  /// pose ailleurs ; en Mode Spectacle il ne fait que sélectionner (Entrée
  /// joue), comme pour un son. En gestion, un clic ouvre
  /// l'édition du modèle (volet de droite comme pour un son, ou page sur mobile).
  Widget _buildSavedMultipadItem(
    SavedMultipad saved,
    int index,
    bool isSelected,
    ColorScheme scheme,
  ) {
    final count = saved.sounds.length;
    final isEmpty = count == 0;
    // Modèle affiché dans le volet d'édition (mode gestion scindé).
    final isEditing = _isSplitLayout && _editingMultipad?.id == saved.id;
    return Material(
      key: _itemKey(index),
      color: isEditing
          ? scheme.primaryContainer.withValues(alpha: isSelected ? 0.55 : 0.35)
          : isSelected
          ? scheme.primary.withValues(alpha: 0.10)
          : Colors.transparent,
      child: _hoverSelectable(
        index,
        InkWell(
          canRequestFocus: false,
          hoverColor: _hoverMovesSelection ? Colors.transparent : null,
          onTap: () {
            setState(() => _selectedIndex = index);
            if (_isQuickSearch && widget.notifier.isLiveSessionActive) return;
            unawaited(_activateSavedMultipad(saved));
          },
          child: Container(
            // Même gabarit que la ligne d'un son (filet de 2 px compris) : les
            // avatars restent alignés d'une ligne à l'autre.
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(width: 2, color: Colors.transparent),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(14, 0, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SoundTypeAvatar(
                  type: saved.commonType,
                  colorValue: saved.colorValue,
                  radius: 14,
                  iconSize: 16,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ScrollingTextSpan(
                        animate: isSelected,
                        span: buildHighlightedSpan(
                          saved.name,
                          _highlightTokens,
                        ),
                      ),
                      Text(
                        isEmpty
                            ? 'Multipad · aucun son, à compléter ou supprimer'
                            : 'Multipad · $count son${count > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isEmpty
                              ? scheme.error
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Aperçu comme pour un son (sauf modèle vide, ou Mode Spectacle
                // sans casque : il sortirait en salle).
                if (!isEmpty &&
                    !widget.notifier.isRoomPreviewBlockedInLive) ...[
                  _buildPreviewButton(
                    scheme,
                    isPlaying: widget.notifier.savedMultipadPreviewIsPlaying(
                      saved,
                    ),
                    onPressed: () =>
                        unawaited(_toggleSavedMultipadPreview(saved)),
                  ),
                  const SizedBox(width: 4),
                ],
                // En gestion, comme un son : pas d'action en fin de ligne (la
                // suppression est dans le volet d'édition).
                if (!_isManage)
                  _roundIconButton(
                    scheme: scheme,
                    icon: AppIcons.layers,
                    iconColor: scheme.primary,
                    onPressed: () => unawaited(_placeSavedMultipad(saved)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle(
    Sound sound,
    ColorScheme scheme, {
    required bool onAir,
    required bool queued,
    required bool inBoard,
    required bool isCurrentVariant,
  }) {
    if (_isMusicPicker) {
      final onBoard = _isMusicOnBoard(sound);
      final label = onAir
          ? 'À l\'antenne'
          : queued
          ? 'En file de passage'
          : onBoard
          ? 'Pad sur la scène'
          : null;
      if (label == null) return const SizedBox.shrink();
      return Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: onAir || queued ? scheme.primary : scheme.onSurfaceVariant,
          fontWeight: onAir || queued ? FontWeight.w600 : FontWeight.normal,
        ),
      );
    }

    if (_isAmbiancePicker) {
      if (!onAir) return const SizedBox.shrink();
      return Text(
        'À l\'antenne',
        style: TextStyle(
          fontSize: 12,
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    if (isCurrentVariant) {
      return Text(
        'En cours de lecture',
        style: TextStyle(
          fontSize: 12,
          color: scheme.primary,
          fontWeight: FontWeight.w600,
        ),
      );
    }

    // Pas de libellé de type : l'avatar l'indique déjà.
    return Row(
      children: [
        if (_isLibrary && inBoard)
          Text(
            'Sur le plateau',
            style: TextStyle(
              fontSize: 12,
              color: scheme.primary.withValues(alpha: 0.8),
            ),
          ),
        if (_isQuickSearch && _localIds != null && !_isLocal(sound)) ...[
          StrokeIcon(
            AppIcons.cloud,
            size: AppIconSize.sm,
            color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
        ],
      ],
    );
  }

  /// Bouton d'aperçu play/pause d'une ligne : lecteur d'aperçu unique, depuis le
  /// point d'entrée du son, jamais sur la voie live (au casque s'il y en a un).
  Widget _buildPreviewButton(
    ColorScheme scheme, {
    required bool isPlaying,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: isPlaying ? 'Pause' : 'Aperçu depuis le point d\'entrée',
      child: _roundIconButton(
        scheme: scheme,
        transport: isPlaying ? TransportGlyph.pause : TransportGlyph.play,
        iconColor: scheme.primary,
        // Pas de fond au survol : l'icône s'éclaircit à peine.
        hoverIconColor: Color.lerp(scheme.primary, scheme.onSurface, 0.35),
        flat: true,
        onPressed: onPressed,
      ),
    );
  }

  /// Coche « déjà joué cette session », avec le nombre de lectures en infobulle.
  Widget _buildPlayedMark(Sound sound, ColorScheme scheme) {
    return Tooltip(
      message:
          'Joué ${widget.notifier.sessionPlayCountFor(sound.id)} '
          'fois cette session',
      child: SizedBox(
        width: _actionButtonSize,
        height: _actionButtonSize,
        child: StrokeIcon(
          AppIcons.checkCircle,
          size: 16,
          color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  /// Fin de ligne : aperçu (sauf variante d'un multipad, qui se déclenche
  /// directement) suivi de l'action propre au mode.
  Widget _buildTrailing(
    Sound sound,
    ColorScheme scheme, {
    required bool onAir,
    required bool queued,
    required bool onPad,
    required bool inBoard,
    required bool isCurrentVariant,
    required int index,
  }) {
    final action = _buildModeAction(
      sound,
      scheme,
      onAir: onAir,
      queued: queued,
      onPad: onPad,
      inBoard: inBoard,
      isCurrentVariant: isCurrentVariant,
    );
    // Recherche rapide : la coche « déjà joué » passe avant l'aperçu.
    final playedMark =
        _isQuickSearch && widget.notifier.hasPlayedInSession(sound.id)
        ? _buildPlayedMark(sound, scheme)
        : null;
    // En Mode Spectacle sans casque configuré, l'aperçu sortirait en salle :
    // pas de bouton plutôt qu'un bouton qui ne fait que refuser. Gestion
    // scindée comprise : le ▶ de la ligne télécharge le son au besoin, ce que
    // l'aperçu du volet de détails (`StartOffsetEditor`) ne fait pas.
    final hasPreview =
        !(_isPadVariant || widget.notifier.isRoomPreviewBlockedInLive);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasUnsupportedAudioExtension(
          sound.relativePath ?? sound.filePath,
        )) ...[
          Tooltip(
            message:
                'Format audio non supporté — convertissez le fichier en MP3 '
                'ou WAV',
            child: SizedBox(
              width: _actionButtonSize,
              height: _actionButtonSize,
              child: StrokeIcon(
                AppIcons.blocked,
                size: AppIconSize.sm,
                color: scheme.error,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
        if (playedMark != null) ...[playedMark, const SizedBox(width: 4)],
        if (hasPreview) ...[
          _buildPreviewButton(
            scheme,
            isPlaying: widget.notifier.libraryPreviewIsPlaying(sound.id),
            onPressed: () => unawaited(_toggleLibraryPreview(sound)),
          ),
          const SizedBox(width: 4),
        ],
        action,
      ],
    );
  }

  Widget _buildModeAction(
    Sound sound,
    ColorScheme scheme, {
    required bool onAir,
    required bool queued,
    required bool onPad,
    required bool inBoard,
    required bool isCurrentVariant,
  }) {
    switch (widget.mode) {
      case QuickSearchMode():
        return _roundIconButton(
          scheme: scheme,
          icon: sound.type == SoundType.music
              ? AppIcons.playlistAdd
              : AppIcons.layers,
          iconColor: scheme.primary,
          onPressed: () => unawaited(_prepareAndClose(sound)),
        );

      case AmbiancePickerMode():
        if (!onAir) return const SizedBox.shrink();
        return SizedBox(
          width: _actionButtonSize,
          height: _actionButtonSize,
          child: StrokeIcon(
            AppIcons.onAir,
            size: AppIconSize.sm,
            color: scheme.primary,
          ),
        );

      case MusicPickerMode():
        if (onAir || queued) {
          return SizedBox(
            width: _actionButtonSize,
            height: _actionButtonSize,
            child: StrokeIcon(
              onAir ? AppIcons.onAir : AppIcons.check,
              size: AppIconSize.sm,
              color: scheme.primary,
            ),
          );
        }
        return const SizedBox.shrink();

      case PadPickerMode():
        final isAdding = _addingSoundIds.contains(sound.id);
        final isRemoving = _removingSoundIds.contains(sound.id);
        if (isAdding || isRemoving) {
          return SizedBox(
            width: _actionButtonSize,
            height: _actionButtonSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: scheme.primary,
            ),
          );
        }
        return SizedBox(
          width: _actionButtonSize,
          height: _actionButtonSize,
          child: StrokeIcon(
            onPad ? AppIcons.check : AppIcons.add,
            color: onPad ? scheme.primary : scheme.onSurfaceVariant,
          ),
        );

      case LibraryMode():
        return _roundIconButton(
          scheme: scheme,
          icon: sound.type == SoundType.music
              ? AppIcons.playlistAdd
              : AppIcons.layers,
          iconColor: inBoard ? scheme.primary : scheme.onSurfaceVariant,
          onPressed: () => unawaited(_prepareAndClose(sound)),
        );

      case ManageMode():
        return const SizedBox.shrink();

      case PadVariantMode():
        if (isCurrentVariant) {
          return SizedBox(
            width: _actionButtonSize,
            height: _actionButtonSize,
            child: StrokeIcon(AppIcons.soundEffect, color: scheme.primary),
          );
        }
        if (widget.notifier.hasPlayedInSession(sound.id)) {
          return Tooltip(
            message: 'Déjà joué cette session',
            child: SizedBox(
              width: _actionButtonSize,
              height: _actionButtonSize,
              child: StrokeIcon(
                AppIcons.checkCircle,
                size: 16,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
          );
        }
        return const SizedBox.shrink();
    }
  }
}
