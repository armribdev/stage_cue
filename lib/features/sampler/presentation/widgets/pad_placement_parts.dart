import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_tokens.dart';
import '../providers/sampler_provider.dart';
import 'threshold_draggable.dart';

// Briques partagées par les vues où l'on pose des pads à la main (clavier,
// décision 0050 ; libre, décision 0055) : pad glissable, cible de dépôt,
// cadre d'un pad, panneau de réserve.

/// Rappel affiché pendant un glisser (« lâchez ici pour retirer… »). Passe à
/// l'accent quand le pointeur est sur la zone de retrait.
class UnassignHint extends StatelessWidget {
  final ValueNotifier<bool> isDragging;
  final bool isOver;
  final String message;

  const UnassignHint({
    super.key,
    required this.isDragging,
    required this.isOver,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: 0,
      right: 0,
      bottom: AppSpacing.lg,
      child: IgnorePointer(
        child: ValueListenableBuilder<bool>(
          valueListenable: isDragging,
          builder: (context, dragging, _) => AnimatedOpacity(
            opacity: dragging ? 1 : 0,
            duration: const Duration(milliseconds: 120),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: AppRadius.radiusMd,
                  border: Border.all(
                    color: isOver
                        ? scheme.primary
                        : AppElevation.border(scheme).color,
                  ),
                ),
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 12,
                    color: isOver ? scheme.primary : scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Panneau du bas : tous les pads du board, rangés comme dans la grille (mêmes
/// rangées, même ordre, mêmes cartes, même taille de cellule). Un pad déjà posé
/// sur une touche y est estompé mais reste glissable (il se déplace ou
/// s'échange). Le panneau fait partie de la cible « lâcher hors d'une touche » :
/// y reposer un pad lui retire sa touche.
class PadTray extends StatelessWidget {
  final List<PadItem> pads;
  final Set<int> assignedIds;
  final Widget Function(BuildContext context, PadItem padItem) cardBuilder;
  final ValueNotifier<bool> isDragging;
  final double itemWidth;
  final double gap;
  final EdgeInsets padding;
  final double maxHeight;

  /// Libellé de section du panneau (en majuscules).
  final String title;

  const PadTray({
    super.key,
    required this.title,
    required this.pads,
    required this.assignedIds,
    required this.cardBuilder,
    required this.isDragging,
    required this.itemWidth,
    required this.gap,
    required this.padding,
    required this.maxHeight,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final rows = <int, List<PadItem>>{};
    for (final item in pads) {
      rows.putIfAbsent(item.pad.rowIndex, () => []).add(item);
    }
    for (final row in rows.values) {
      row.sort((a, b) => a.pad.sortOrder.compareTo(b.pad.sortOrder));
    }
    final rowIndices = rows.keys.toList()..sort();

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: AppElevation.border(scheme)),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Même calcul que la grille de pads.
            final columns = math.max(
              2,
              (constraints.maxWidth / itemWidth).floor(),
            );
            final cellWidth =
                (constraints.maxWidth -
                    padding.horizontal -
                    (columns - 1) * gap) /
                columns;
            final cellHeight = cellWidth / 1.4;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                padding.left,
                AppSpacing.md,
                padding.right,
                padding.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.sectionLabel(context)),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < rowIndices.length; i++) ...[
                    if (i > 0) SizedBox(height: gap),
                    Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        for (final item in rows[rowIndices[i]]!)
                          SizedBox(
                            key: ValueKey<int>(item.pad.id),
                            width: cellWidth,
                            height: cellHeight,
                            child: Opacity(
                              opacity: assignedIds.contains(item.pad.id)
                                  ? 0.35
                                  : 1,
                              child: DraggablePad(
                                padItem: item,
                                enabled: true,
                                isDragging: isDragging,
                                child: cardBuilder(context, item),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Rend [child] glissable (donnée : l'id du pad) quand [enabled]. Le geste ne
/// s'accroche qu'après un déplacement (`ThresholdDraggable`), pour qu'un simple
/// clic continue de déclencher le pad.
class DraggablePad extends StatelessWidget {
  final PadItem padItem;
  final bool enabled;
  final ValueNotifier<bool> isDragging;
  final Widget child;

  const DraggablePad({
    super.key,
    required this.padItem,
    required this.enabled,
    required this.isDragging,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final scheme = Theme.of(context).colorScheme;
    return ThresholdDraggable<int>(
      data: padItem.pad.id,
      onDragStarted: () => isDragging.value = true,
      onDragEnd: (_) => isDragging.value = false,
      childWhenDragging: Opacity(opacity: 0.35, child: child),
      feedback: Material(
        type: MaterialType.transparency,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: AppRadius.radiusMd,
            border: Border.all(color: scheme.primary),
          ),
          child: Text(
            padItem.displayName,
            style: TextStyle(fontSize: 12, color: scheme.onSurface),
          ),
        ),
      ),
      child: child,
    );
  }
}

/// Cible de dépôt d'un pad : un contour d'accent signale la cible survolée.
class PadDropZone extends StatelessWidget {
  final void Function(int padId) onDrop;
  final Widget child;

  const PadDropZone({super.key, required this.onDrop, required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DragTarget<int>(
      onAcceptWithDetails: (details) => onDrop(details.data),
      builder: (context, candidates, _) => Stack(
        children: [
          child,
          if (candidates.isNotEmpty)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: AppRadius.radiusMd,
                    border: Border.all(color: scheme.primary, width: 2),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Cadre commun d'un pad dans cette vue (touche ou pastille) : fond et
/// bordure selon l'état — couleur du pad, lecture, disponibilité —, même
/// langage que `PadButton`, en plus compact.
class PadTileFrame extends StatelessWidget {
  final PadItem padItem;
  final void Function(PadItem padItem) onTap;
  final void Function(PadItem padItem)? onEdit;
  final bool isHighlighted;
  final Widget child;

  const PadTileFrame({
    super.key,
    required this.padItem,
    required this.onTap,
    required this.onEdit,
    required this.isHighlighted,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Rebuild ciblé sur la révision du pad (téléchargement, disponibilité),
    // comme `PadCard` : l'état d'un pad change sans que la vue soit reconstruite.
    return ListenableBuilder(
      listenable: padItem.revision,
      builder: (context, _) {
        final colorValue = padItem.pad.colorValue;
        final custom = colorValue != null ? Color(colorValue) : null;
        final isReady = padItem.isPlayable || padItem.appearsReady;
        final fill = padItem.isPlaying
            ? (custom?.withValues(alpha: 0.75) ?? scheme.primaryContainer)
            : (custom ??
                  scheme.surfaceContainerHighest.withValues(alpha: 0.75));
        final border = isHighlighted
            ? scheme.primary
            : padItem.isPlaying
            ? scheme.primary.withValues(alpha: 0.85)
            : scheme.outlineVariant.withValues(alpha: 0.45);
        final edit = onEdit;
        return Tooltip(
          message: padItem.displayName,
          waitDuration: const Duration(milliseconds: 600),
          child: Material(
            color: fill,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: AppRadius.radiusMd,
              side: BorderSide(color: border, width: isHighlighted ? 2 : 1),
            ),
            child: InkWell(
              onTap: () => onTap(padItem),
              onLongPress: edit == null ? null : () => edit(padItem),
              onSecondaryTap: edit == null ? null : () => edit(padItem),
              // Pas encore jouable (à télécharger, hors ligne…) : estompé, mais
              // cliquable — un clic lance la préparation, comme sur la grille.
              child: Opacity(opacity: isReady ? 1 : 0.55, child: child),
            ),
          ),
        );
      },
    );
  }
}
