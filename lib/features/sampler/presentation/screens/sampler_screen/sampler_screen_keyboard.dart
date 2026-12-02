// ignore_for_file: invalid_use_of_protected_member
// `setState` est appelé depuis une extension du State (mêmes appels qu'avant le
// découpage en `part`) : l'avertissement ne vise pas un vrai mauvais usage.

part of '../sampler_screen.dart';

/// Vue « clavier » du board et bascule entre les vues. Méthodes de
/// [_SamplerScreenState] extraites via extension dans le même `part`.
extension _SamplerScreenKeyboard on _SamplerScreenState {
  /// Vues de [board] qui peuvent s'afficher ici. Les raccourcis clavier
  /// n'existent que sur poste desktop natif (voir `initState`) : ailleurs, la
  /// vue clavier n'aurait que des touches mortes.
  List<BoardView> _offeredViews(SoundBoard? board) => [
    for (final view in board?.views ?? const [BoardView.grid])
      if (view.isAvailableHere) view,
  ];

  /// Vues qu'on peut encore ajouter à [board] depuis cet appareil.
  List<BoardView> _addableViews(SoundBoard? board) => [
    if (board != null)
      for (final view in BoardView.values)
        if (view.isAvailableHere && !board.hasView(view)) view,
  ];

  /// Vue réellement affichée : la dernière choisie si la scène l'offre, sinon la
  /// première qu'elle offre. Une scène dont aucune vue ne s'affiche ici (clavier
  /// seul, sur mobile) retombe sur la grille : tout pad y a une place.
  BoardView get _boardView {
    final offered = _offeredViews(_notifier.state.selectedBoard);
    final preferred = widget.services.appPreferences.boardView;
    if (offered.contains(preferred)) return preferred;
    return offered.isEmpty ? BoardView.grid : offered.first;
  }

  /// Donne une vue de plus à la scène affichée, puis l'affiche.
  Future<void> _addBoardView(BoardView view) async {
    final board = _notifier.state.selectedBoard;
    if (board == null || !_isEditable) return;
    final ok = await _notifier.addBoardView(board, view);
    if (!mounted) return;
    if (!ok) {
      showCopyableSnackBar(context, "Erreur lors de l'ajout de la vue");
      return;
    }
    _setBoardView(view);
  }

  void _setBoardView(BoardView next) {
    if (next == _boardView) return;
    // `setBoardView` met à jour la valeur en mémoire avant son premier `await`.
    unawaited(widget.services.appPreferences.setBoardView(next));
    setState(() {
      // Un glisser en cours ne survit pas au démontage de la grille.
      _draggingPadId = null;
      _dropTarget = null;
      _editDragUiReady = false;
    });
  }

  Widget _buildKeyboardView(BuildContext context, SamplerState state) {
    // Les touches sont une donnée du pad (décision 0054) : une réassignation,
    // ici ou dans les détails d'un pad, passe par le notifier et reconstruit la
    // vue avec son état.
    return KeyboardPadsView(
      pads: [
        for (final pad in state.pads)
          if (!pad.isDraft && _shouldShowPadOnGrid(pad)) pad,
      ],
      hotkeyForPad: _notifier.hotkeyForPad,
      onTap: (padItem) => unawaited(_handlePadTap(context, padItem)),
      // Mode Spectacle : assignation et édition verrouillées, comme sur la
      // grille (déclencher reste permis).
      onAssign: _isEditable ? _notifier.setPadHotkeys : null,
      onEdit: _isEditable
          ? (padItem) => PadDetailsScreen.open(
              context,
              padItem: _notifier.findPadItemById(padItem.pad.id) ?? padItem,
              notifier: _notifier,
            )
          : null,
      highlightedPadId: _highlightedPadId,
      padding: _padsGridScrollPadding(context),
      // Hors Mode Spectacle : réserve de pads sous le clavier, mêmes cartes
      // que la grille (avec crayon et croix, comme elle).
      trayCardBuilder: _isEditable
          ? (context, padItem) => _buildPadWidget(context, state, padItem)
          : null,
      cueActionFor: _cueActionFor,
      isCueActive: _isCueActive,
      trayItemWidth: _itemWidth,
      trayGap: _editRowGap,
    );
  }
}
