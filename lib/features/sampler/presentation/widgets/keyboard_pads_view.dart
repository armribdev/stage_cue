import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../models/keyboard_layout.dart';
import '../providers/sampler_provider.dart';
import 'pad_placement_parts.dart';

/// Vue « clavier » d'un board : chaque pad est posé sur la touche qui le
/// déclenche (`Pad.hotkey`), les touches sans pad restent
/// dessinées en creux. Un pad sans touche dessinée (aucune, collision,
/// flèches…) n'apparaît pas ici : il se place par le menu d'une touche vide.
///
/// Un clic sur un pad le déclenche ([onTap], le même chemin que la grille et
/// que le raccourci clavier). Quand [onAssign] est fourni, on y assigne aussi
/// les touches : glisser un pad sur une touche (vide : il s'y place ; occupée :
/// les deux s'échangent), le lâcher **ailleurs que sur une touche** (il perd sa
/// touche), ou cliquer une touche vide pour choisir un pad.
class KeyboardPadsView extends StatefulWidget {
  /// Pads à montrer, dans l'ordre du board (brouillons exclus par l'appelant).
  final List<PadItem> pads;
  final int? Function(int padId) hotkeyForPad;
  final void Function(PadItem padItem) onTap;

  /// Applique des changements de touches (`padId → keyId`, `null` = retirer).
  /// `null` verrouille l'assignation (Mode Spectacle).
  final Future<void> Function(Map<int, int?> changes)? onAssign;

  /// Ouvre les réglages du pad (appui long ou clic droit) ; `null` en Mode
  /// Spectacle, où l'édition est verrouillée.
  final void Function(PadItem padItem)? onEdit;
  final int? highlightedPadId;
  final EdgeInsets padding;

  /// Écoute d'un pad au casque (icône de la touche) ; `null`, ou `null` rendu
  /// pour un pad, masque l'icône (sortie séparée absente, Mode Spectacle…).
  final VoidCallback? Function(PadItem padItem)? cueActionFor;

  /// L'écoute de ce pad est en cours (l'icône passe à l'accent).
  final bool Function(PadItem padItem)? isCueActive;

  /// Carte d'un pad dans la colonne de droite, la même que celle de la grille.
  /// La colonne (les pads sans touche, empilés dans l'ordre du board) n'existe
  /// que quand l'assignation est permise et que ce builder est fourni : elle
  /// sert de réserve d'où glisser les pads vers les touches.
  final Widget Function(BuildContext context, PadItem padItem)? trayCardBuilder;

  /// Largeur cible d'une carte et espacement de la colonne : ceux de la grille,
  /// pour que les cartes aient exactement la même taille et la même coupe.
  final double trayItemWidth;
  final double trayGap;

  const KeyboardPadsView({
    super.key,
    required this.pads,
    required this.hotkeyForPad,
    required this.onTap,
    this.onAssign,
    this.onEdit,
    this.highlightedPadId,
    this.padding = const EdgeInsets.all(16),
    this.cueActionFor,
    this.isCueActive,
    this.trayCardBuilder,
    this.trayItemWidth = 180,
    this.trayGap = 14,
  });

  @override
  State<KeyboardPadsView> createState() => _KeyboardPadsViewState();
}

class _KeyboardPadsViewState extends State<KeyboardPadsView> {
  /// Côté maximal d'une touche : au-delà, le clavier ne ressemblerait plus à un
  /// clavier. En dessous, la touche rétrécit avec la fenêtre.
  static const double _maxUnit = 72;

  /// État du glisser en cours (voir [PadDragState]).
  final PadDragState _drag = PadDragState();

  /// Taille d'une carte de la colonne de pads, posée à chaque `build` : celle
  /// que garde le pad glissé tant qu'il ne survole aucune touche.
  Size _cardSize = Size.zero;

  late KeyboardPadAssignment _assignment;

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  bool get _canAssign => widget.onAssign != null;

  void _apply(Map<int, int?> changes) {
    final onAssign = widget.onAssign;
    if (onAssign == null || changes.isEmpty) return;
    onAssign(changes);
  }

  void _dropPad(int padId, int? targetKeyId) {
    PadItem? dragged;
    for (final item in widget.pads) {
      if (item.pad.id == padId) dragged = item;
    }
    if (dragged == null) return;
    _apply(
      planPadDrop(
        dragged: dragged,
        targetKeyId: targetKeyId,
        assignment: _assignment,
        hotkeyForPad: widget.hotkeyForPad,
      ),
    );
  }

  /// Clic sur une touche vide : menu des pads sans touche sur le clavier.
  Future<void> _openAssignMenu(
    BuildContext context,
    Offset position,
    KeyboardKeySpec key,
  ) async {
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final loose = _assignment.loose;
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
          child: Text(
            'ASSIGNER À ${key.label}',
            style: AppTextStyles.sectionLabel(context),
          ),
        ),
        if (loose.isEmpty)
          const PopupMenuItem<int>(
            enabled: false,
            height: AppMenu.itemHeight,
            padding: AppMenu.itemPadding,
            child: Text('Tous les pads ont une touche'),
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
    if (chosen != null) _dropPad(chosen, key.keyId);
  }

  @override
  Widget build(BuildContext context) {
    _assignment = assignPadsToKeys(widget.pads, widget.hotkeyForPad);
    final padding = widget.padding;
    final cardBuilder = widget.trayCardBuilder;
    return LayoutBuilder(
      builder: (context, constraints) {
        _cardSize = padTrayCardSize(
          itemWidth: widget.trayItemWidth,
          viewWidth: constraints.maxWidth,
        );
        // Dans un défilement la hauteur n'est pas bornée : sans hauteur
        // minimale, `Center` ne centrerait que horizontalement. La hauteur
        // utile est celle de la zone du clavier, panneau de pads exclu.
        Widget buildKeyboard() => LayoutBuilder(
          builder: (context, area) {
            // Largeur de la zone du clavier, colonne de pads exclue.
            final unit = math.max(
              0.0,
              math.min(
                _maxUnit,
                (area.maxWidth - padding.horizontal) / kAzertyWidthUnits,
              ),
            );
            return SingleChildScrollView(
              padding: padding,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: math.max(0, area.maxHeight - padding.vertical),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final row in kAzertyRows) _buildRow(row, unit),
                    ],
                  ),
                ),
              ),
            );
          },
        );
        if (!_canAssign) return buildKeyboard();
        // Toute la zone, colonne de pads comprise, est une cible : lâcher un pad
        // ailleurs que sur une touche (les cibles des touches, plus profondes,
        // passent avant) lui retire sa touche.
        return DragTarget<int>(
          onAcceptWithDetails: (details) => _dropPad(details.data, null),
          builder: (context, candidates, _) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    buildKeyboard(),
                    UnassignHint(
                      isDragging: _drag.isDragging,
                      isOver: candidates.isNotEmpty,
                      message:
                          "Lâchez hors d'une touche pour retirer sa touche",
                    ),
                  ],
                ),
              ),
              if (cardBuilder != null && widget.pads.isNotEmpty)
                PadTray(
                  title: 'SANS TOUCHE · GLISSEZ-LES SUR UNE TOUCHE',
                  emptyMessage: 'Tous les pads ont une touche',
                  pads: _assignment.loose,
                  cardBuilder: cardBuilder,
                  drag: _drag,
                  cardSize: _cardSize,
                  gap: widget.trayGap,
                  padding: padding,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(KeyboardRow row, double unit) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: row.indent * unit),
        for (final key in row.keys)
          SizedBox(
            width: key.width * unit,
            height: unit,
            child: Padding(
              padding: const EdgeInsets.all(3),
              child: _buildKey(key),
            ),
          ),
      ],
    );
  }

  Widget _buildKey(KeyboardKeySpec key) {
    final padItem = _assignment.onKeys[key.keyId];
    final Widget content = padItem == null
        ? _EmptyKey(
            label: key.label,
            onTapUp: _canAssign
                ? (context, position) => _openAssignMenu(context, position, key)
                : null,
          )
        : DraggablePad(
            padItem: padItem,
            enabled: _canAssign,
            drag: _drag,
            cardBuilder: widget.trayCardBuilder,
            cardSize: _cardSize,
            child: _padTile(key, padItem),
          );
    if (!_canAssign) return content;
    return PadDropZone(
      onDrop: (padId) => _dropPad(padId, key.keyId),
      drag: _drag,
      // Le pad glissé prend l'allure qu'il aurait sur cette touche.
      preview: (context, padItem) => _padTile(key, padItem, interactive: false),
      child: content,
    );
  }

  /// Un pad posé sur [key]. Hors [interactive] (le pad suivi par le pointeur),
  /// ni réglages ni surbrillance.
  Widget _padTile(
    KeyboardKeySpec key,
    PadItem padItem, {
    bool interactive = true,
  }) {
    final onEdit = interactive ? widget.onEdit : null;
    return PadTileFrame(
      padItem: padItem,
      onTap: widget.onTap,
      onEdit: onEdit,
      isHighlighted: interactive && widget.highlightedPadId == padItem.pad.id,
      child: PadTileBody(
        label: key.label,
        padItem: padItem,
        onCue: widget.cueActionFor?.call(padItem),
        isCueActive: widget.isCueActive?.call(padItem) ?? false,
        onEdit: onEdit == null ? null : () => onEdit(padItem),
      ),
    );
  }
}

/// Touche sans pad : un contour discret et son libellé. Cliquable quand
/// [onTapUp] est fourni (assigner un pad).
class _EmptyKey extends StatelessWidget {
  final String label;
  final void Function(BuildContext context, Offset position)? onTapUp;

  const _EmptyKey({required this.label, this.onTapUp});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final onTapUp = this.onTapUp;
    final key = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.radiusMd,
        border: Border.fromBorderSide(AppElevation.border(scheme)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
        child: Align(
          alignment: Alignment.topLeft,
          child: Text(
            label,
            style: AppFonts.monoStyle(
              TextStyle(
                fontSize: 10,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
        ),
      ),
    );
    if (onTapUp == null) return key;
    return Tooltip(
      message: 'Assigner un pad à cette touche',
      waitDuration: const Duration(milliseconds: 600),
      child: InkWell(
        borderRadius: AppRadius.radiusMd,
        onTapUp: (details) => onTapUp(context, details.globalPosition),
        child: key,
      ),
    );
  }
}
