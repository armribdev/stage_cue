import 'dart:math' as math;

import 'package:flutter/material.dart';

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

  /// Carte d'un pad dans le panneau du bas, la même que celle de la grille.
  /// Le panneau (tous les pads, ceux déjà sur une touche estompés) n'existe que
  /// quand l'assignation est permise et que ce builder est fourni : il sert de
  /// réserve d'où glisser les pads vers les touches.
  final Widget Function(BuildContext context, PadItem padItem)? trayCardBuilder;

  /// Largeur cible d'une carte et espacement du panneau : ceux de la grille,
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

  /// Part de la hauteur que le panneau de pads peut prendre avant de défiler :
  /// le clavier garde de la place.
  static const double _trayMaxHeightFraction = 0.45;

  /// Un pad est en cours de glisser. Notifier plutôt que `setState` : seule la
  /// rappel de dépôt en dépend, et reconstruire la vue au démarrage du
  /// geste démonterait le `Draggable` en cours d'accrochage.
  final ValueNotifier<bool> _isDragging = ValueNotifier<bool>(false);

  late KeyboardPadAssignment _assignment;

  @override
  void dispose() {
    _isDragging.dispose();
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
        final available = constraints.maxWidth - padding.horizontal;
        final unit = math.max(
          0.0,
          math.min(_maxUnit, available / kAzertyWidthUnits),
        );
        // Dans un défilement la hauteur n'est pas bornée : sans hauteur
        // minimale, `Center` ne centrerait que horizontalement. La hauteur
        // utile est celle de la zone du clavier, panneau de pads exclu.
        Widget buildKeyboard() => LayoutBuilder(
          builder: (context, area) => SingleChildScrollView(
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
          ),
        );
        if (!_canAssign) return buildKeyboard();
        final assignedIds = {
          for (final item in _assignment.onKeys.values) item.pad.id,
        };
        // Toute la zone, panneau compris, est une cible : lâcher un pad
        // ailleurs que sur une touche (les cibles des touches, plus profondes,
        // passent avant) lui retire sa touche.
        return DragTarget<int>(
          onAcceptWithDetails: (details) => _dropPad(details.data, null),
          builder: (context, candidates, _) => Column(
            // Pleine largeur : sans cela le panneau se rétrécit à son contenu
            // et se retrouve centré au lieu de partir du bord, comme la grille.
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  children: [
                    buildKeyboard(),
                    UnassignHint(
                      isDragging: _isDragging,
                      isOver: candidates.isNotEmpty,
                      message:
                          "Lâchez hors d'une touche pour retirer sa touche",
                    ),
                  ],
                ),
              ),
              if (cardBuilder != null && widget.pads.isNotEmpty)
                PadTray(
                  title: 'PADS · GLISSEZ-LES SUR UNE TOUCHE',
                  pads: widget.pads,
                  assignedIds: assignedIds,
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
            isDragging: _isDragging,
            child: PadTileFrame(
              padItem: padItem,
              onTap: widget.onTap,
              onEdit: widget.onEdit,
              isHighlighted: widget.highlightedPadId == padItem.pad.id,
              child: _PadKeyBody(label: key.label, padItem: padItem),
            ),
          );
    if (!_canAssign) return content;
    return PadDropZone(
      onDrop: (padId) => _dropPad(padId, key.keyId),
      child: content,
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

/// Contenu d'une touche occupée : libellé de la touche en haut à gauche, nom du
/// pad dessous.
class _PadKeyBody extends StatelessWidget {
  final String label;
  final PadItem padItem;

  const _PadKeyBody({required this.label, required this.padItem});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppFonts.monoStyle(
              TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Text(
                padItem.displayName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  height: 1.15,
                  fontWeight: padItem.isPlaying
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
