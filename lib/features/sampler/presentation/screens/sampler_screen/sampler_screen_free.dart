// ignore_for_file: invalid_use_of_protected_member
// Méthodes d'une extension du State dans le même `part` : l'avertissement ne
// vise pas un vrai mauvais usage.

part of '../sampler_screen.dart';

/// Vue « Libre » du board (décision 0055). Méthodes de [_SamplerScreenState]
/// extraites via extension dans le même `part`.
extension _SamplerScreenFree on _SamplerScreenState {
  Widget _buildFreeView(
    BuildContext context,
    SamplerState state,
    SoundBoard board,
  ) {
    // Taille et cellules sont des données de la scène : toute écriture passe par
    // le notifier, qui reconstruit la vue avec son état.
    return FreePadsView(
      pads: [
        for (final pad in state.pads)
          if (!pad.isDraft && _shouldShowPadOnGrid(pad)) pad,
      ],
      cols: board.freeCols,
      rows: board.freeRows,
      onTap: (padItem) => unawaited(_handlePadTap(context, padItem)),
      // Mode Spectacle : pose, taille et édition verrouillées, comme sur la
      // grille (déclencher reste permis).
      onPlace: _isEditable ? _notifier.setPadFreePlaces : null,
      onCreate: _isEditable
          ? (cell) => unawaited(_openAddPadFlow(board, placeAt: cell))
          : null,
      onResize: _isEditable
          ? (cols, rows) => _resizeFreeGrid(board, cols, rows)
          : null,
      onEdit: _isEditable
          ? (padItem) => PadDetailsScreen.open(
              context,
              padItem: _notifier.findPadItemById(padItem.pad.id) ?? padItem,
              notifier: _notifier,
            )
          : null,
      highlightedPadId: _highlightedPadId,
      padding: _padsGridScrollPadding(context),
      // La carte de la grille sert partout, Mode Spectacle compris : les pads
      // posés ont les mêmes boutons qu'en mode normal.
      cardBuilder: (context, padItem) =>
          _buildPadWidget(context, state, padItem),
      cueActionFor: _cueActionFor,
      isCueActive: _isCueActive,
      itemWidth: _itemWidth,
      gap: _editRowGap,
    );
  }

  /// Change la taille de la grille libre ; si des pads posés en sortiraient, la
  /// réduction est refusée et on nomme ces pads (rien n'est déplacé).
  Future<void> _resizeFreeGrid(SoundBoard board, int cols, int rows) async {
    final blocking = await _notifier.setFreeGridSize(board, cols, rows);
    if (!mounted || blocking == null) return;
    final names = blocking.take(3).map((item) => item.displayName).join(', ');
    final more = blocking.length > 3
        ? ' et ${blocking.length - 3} autre(s)'
        : '';
    showCopyableSnackBar(
      context,
      'Réduction refusée : $names$more '
      '${blocking.length > 1 ? 'sont posés' : 'est posé'} hors de la grille. '
      'Déplacez-${blocking.length > 1 ? 'les' : 'le'} d\'abord.',
    );
  }
}
