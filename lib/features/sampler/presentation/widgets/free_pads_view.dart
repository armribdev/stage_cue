import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/free_grid.dart';
import '../models/free_layout.dart';
import '../providers/sampler_provider.dart';
import 'boxed_icon_button.dart';
import 'pad_placement_parts.dart';

/// Vue « Libre » d'un board (décision 0055) : une grille de [cols] × [rows]
/// cellules, chaque pad posé sur la cellule de son choix (1 × 1). Les cellules
/// sans pad restent dessinées en creux ; un pad non posé (ou hors de la taille
/// courante) n'y figure pas, il est dans la réserve sous la grille.
///
/// Un clic sur un pad le déclenche ([onTap], le même chemin que la grille).
/// Quand [onPlace] est fourni, on y pose aussi les pads : glisser un pad sur
/// une cellule (vide : il s'y place ; occupée : les deux s'échangent), le lâcher
/// **ailleurs que sur une cellule** (retour à la réserve), ou cliquer une
/// cellule vide pour choisir un pad. [onResize] règle la taille de la grille.
class FreePadsView extends StatefulWidget {
  /// Pads à montrer, dans l'ordre du board (brouillons exclus par l'appelant).
  final List<PadItem> pads;
  final int cols;
  final int rows;
  final void Function(PadItem padItem) onTap;

  /// Applique des changements de cellules (`padId → cellule`, `null` = réserve).
  /// `null` verrouille la pose (Mode Spectacle).
  final Future<void> Function(Map<int, FreeCell?> changes)? onPlace;

  /// Crée un pad sur [FreeCell] (entrée « Nouveau pad… » du menu d'une cellule
  /// vide). `null` masque l'entrée.
  final void Function(FreeCell cell)? onCreate;

  /// Demande une autre taille de grille. `null` masque le réglage (Mode
  /// Spectacle). Le refus d'une réduction se traite chez l'appelant.
  final Future<void> Function(int cols, int rows)? onResize;

  /// Ouvre les réglages du pad (appui long ou clic droit) ; `null` en Mode
  /// Spectacle, où l'édition est verrouillée.
  final void Function(PadItem padItem)? onEdit;
  final int? highlightedPadId;
  final EdgeInsets padding;

  /// Carte d'un pad dans la réserve, la même que celle de la grille. Sans lui
  /// (ou sans [onPlace]) la réserve n'existe pas.
  final Widget Function(BuildContext context, PadItem padItem)? trayCardBuilder;
  final double trayItemWidth;
  final double trayGap;

  const FreePadsView({
    super.key,
    required this.pads,
    required this.cols,
    required this.rows,
    required this.onTap,
    this.onPlace,
    this.onResize,
    this.onCreate,
    this.onEdit,
    this.highlightedPadId,
    this.padding = const EdgeInsets.all(16),
    this.trayCardBuilder,
    this.trayItemWidth = 180,
    this.trayGap = 14,
  });

  @override
  State<FreePadsView> createState() => _FreePadsViewState();
}

class _FreePadsViewState extends State<FreePadsView> {
  /// Côté maximal d'une cellule : au-delà, une petite grille paraîtrait énorme.
  static const double _maxCellWidth = 160;

  /// Rapport largeur / hauteur d'une cellule : celui d'un pad de la grille.
  static const double _cellAspect = 1.4;

  static const double _trayMaxHeightFraction = 0.45;

  /// Valeur du menu d'une cellule vide pour « Nouveau pad… » (un id de pad est
  /// toujours positif).
  static const int _createPadChoice = -1;

  /// Un pad est en cours de glisser. Notifier plutôt que `setState` : reconstruire
  /// la vue au démarrage du geste démonterait le `Draggable` en cours d'accrochage.
  final ValueNotifier<bool> _isDragging = ValueNotifier<bool>(false);

  late FreePlacement _placement;

  @override
  void dispose() {
    _isDragging.dispose();
    super.dispose();
  }

  bool get _canPlace => widget.onPlace != null;

  void _dropPad(int padId, FreeCell? target) {
    final onPlace = widget.onPlace;
    if (onPlace == null) return;
    PadItem? dragged;
    for (final item in widget.pads) {
      if (item.pad.id == padId) dragged = item;
    }
    if (dragged == null) return;
    final changes = planFreeDrop(
      dragged: dragged,
      target: target,
      placement: _placement,
    );
    if (changes.isNotEmpty) onPlace(changes);
  }

  /// Clic sur une cellule vide : menu des pads qui ne sont pas dans la grille.
  Future<void> _openPlaceMenu(
    BuildContext context,
    Offset position,
    FreeCell cell,
  ) async {
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final loose = _placement.loose;
    final onCreate = widget.onCreate;
    final chosen = await showMenu<int>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(position.dx, position.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      popUpAnimationStyle: AnimationStyle.noAnimation,
      items: [
        PopupMenuItem<int>(
          enabled: false,
          height: AppMenu.itemHeight,
          padding: AppMenu.itemPadding,
          child: Text('POSER ICI', style: AppTextStyles.sectionLabel(context)),
        ),
        if (onCreate != null)
          const PopupMenuItem<int>(
            value: _createPadChoice,
            height: AppMenu.itemHeight,
            padding: AppMenu.itemPadding,
            child: Text('Nouveau pad…'),
          ),
        if (loose.isEmpty)
          const PopupMenuItem<int>(
            enabled: false,
            height: AppMenu.itemHeight,
            padding: AppMenu.itemPadding,
            child: Text('Tous les pads sont posés'),
          ),
        for (final item in loose)
          PopupMenuItem<int>(
            value: item.pad.id,
            height: AppMenu.itemHeight,
            padding: AppMenu.itemPadding,
            child: Text(
              item.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
    );
    if (chosen == null) return;
    if (chosen == _createPadChoice) {
      onCreate?.call(cell);
    } else {
      _dropPad(chosen, cell);
    }
  }

  @override
  Widget build(BuildContext context) {
    _placement = placePadsOnCells(widget.pads, widget.cols, widget.rows);
    final padding = widget.padding;
    final cardBuilder = widget.trayCardBuilder;

    Widget buildGrid() => LayoutBuilder(
      builder: (context, area) {
        final availableWidth = math.max(
          0.0,
          area.maxWidth - padding.horizontal,
        );
        final availableHeight = math.max(
          0.0,
          area.maxHeight - padding.vertical,
        );
        // La grille tient dans la zone, à largeur et hauteur de cellule liées.
        final cellWidth = math.min(
          _maxCellWidth,
          math.min(
            availableWidth / widget.cols,
            availableHeight * _cellAspect / widget.rows,
          ),
        );
        final cellHeight = cellWidth / _cellAspect;
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: math.max(0, availableHeight),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var row = 0; row < widget.rows; row++)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var col = 0; col < widget.cols; col++)
                          SizedBox(
                            width: cellWidth,
                            height: cellHeight,
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: _buildCell((col: col, row: row)),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!_canPlace) return buildGrid();

    final placedIds = {
      for (final item in _placement.onCells.values) item.pad.id,
    };
    return LayoutBuilder(
      builder: (context, constraints) {
        // Toute la zone, réserve comprise, est une cible : lâcher un pad ailleurs
        // que sur une cellule (les cibles des cellules, plus profondes, passent
        // avant) le renvoie à la réserve.
        return DragTarget<int>(
          onAcceptWithDetails: (details) => _dropPad(details.data, null),
          builder: (context, candidates, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.onResize != null)
                _SizeBar(
                  cols: widget.cols,
                  rows: widget.rows,
                  padding: padding,
                  onResize: widget.onResize!,
                ),
              Expanded(
                child: Stack(
                  children: [
                    buildGrid(),
                    UnassignHint(
                      isDragging: _isDragging,
                      isOver: candidates.isNotEmpty,
                      message:
                          "Lâchez hors d'une cellule pour renvoyer le pad à la réserve",
                    ),
                  ],
                ),
              ),
              if (cardBuilder != null && widget.pads.isNotEmpty)
                PadTray(
                  title: 'PADS · GLISSEZ-LES SUR UNE CELLULE',
                  pads: widget.pads,
                  assignedIds: placedIds,
                  cardBuilder: cardBuilder,
                  isDragging: _isDragging,
                  itemWidth: widget.trayItemWidth,
                  gap: widget.trayGap,
                  padding: padding,
                  maxHeight: constraints.maxHeight * _trayMaxHeightFraction,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCell(FreeCell cell) {
    final padItem = _placement.onCells[cell];
    final Widget content = padItem == null
        ? _EmptyCell(
            onTapUp: _canPlace
                ? (context, position) => _openPlaceMenu(context, position, cell)
                : null,
          )
        : DraggablePad(
            padItem: padItem,
            enabled: _canPlace,
            isDragging: _isDragging,
            child: PadTileFrame(
              padItem: padItem,
              onTap: widget.onTap,
              onEdit: widget.onEdit,
              isHighlighted: widget.highlightedPadId == padItem.pad.id,
              child: _PadCellBody(padItem: padItem),
            ),
          );
    if (!_canPlace) return content;
    return PadDropZone(
      onDrop: (padId) => _dropPad(padId, cell),
      child: content,
    );
  }
}

/// Réglage de la taille de la grille : colonnes et rangées, un pas à la fois.
class _SizeBar extends StatelessWidget {
  final int cols;
  final int rows;
  final EdgeInsets padding;
  final Future<void> Function(int cols, int rows) onResize;

  const _SizeBar({
    required this.cols,
    required this.rows,
    required this.padding,
    required this.onResize,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        padding.left,
        AppSpacing.md,
        padding.right,
        0,
      ),
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('GRILLE', style: AppTextStyles.sectionLabel(context)),
          _Stepper(
            label: 'Colonnes',
            unit: 'col.',
            value: cols,
            onChanged: (value) => onResize(value, rows),
          ),
          Text('×', style: TextStyle(color: scheme.onSurfaceVariant)),
          _Stepper(
            label: 'Rangées',
            unit: 'rang.',
            value: rows,
            onChanged: (value) => onResize(cols, value),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final String unit;
  final int value;
  final void Function(int value) onChanged;

  const _Stepper({
    required this.label,
    required this.unit,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BoxedIconButton(
          icon: AppIcons.remove,
          tooltip: '$label −1',
          size: 28,
          compact: true,
          onPressed: value > kFreeGridMin ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 72,
          child: Text(
            '$value $unit',
            textAlign: TextAlign.center,
            style: AppFonts.monoStyle(
              TextStyle(fontSize: 12, color: scheme.onSurface),
            ),
          ),
        ),
        BoxedIconButton(
          icon: AppIcons.add,
          tooltip: '$label +1',
          size: 28,
          compact: true,
          onPressed: value < kFreeGridMax ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}

/// Cellule sans pad : un contour discret. Cliquable quand [onTapUp] est fourni
/// (poser un pad).
class _EmptyCell extends StatelessWidget {
  final void Function(BuildContext context, Offset position)? onTapUp;

  const _EmptyCell({this.onTapUp});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onTapUp = this.onTapUp;
    final cell = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.radiusMd,
        border: Border.fromBorderSide(AppElevation.border(scheme)),
      ),
      child: const SizedBox.expand(),
    );
    if (onTapUp == null) return cell;
    return Tooltip(
      message: 'Poser un pad ici',
      waitDuration: const Duration(milliseconds: 600),
      child: InkWell(
        borderRadius: AppRadius.radiusMd,
        onTapUp: (details) => onTapUp(context, details.globalPosition),
        child: cell,
      ),
    );
  }
}

/// Contenu d'une cellule occupée : le nom du pad.
class _PadCellBody extends StatelessWidget {
  final PadItem padItem;

  const _PadCellBody({required this.padItem});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Text(
          padItem.displayName,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            height: 1.15,
            fontWeight: padItem.isPlaying ? FontWeight.w700 : FontWeight.w500,
            color: scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
