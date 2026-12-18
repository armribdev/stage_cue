import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_tokens.dart';
import '../providers/sampler_provider.dart';
import 'pad_button.dart';
import 'threshold_draggable.dart';

// Briques partagées par les vues où l'on pose des pads à la main (clavier,
// décision 0050 ; libre, décision 0055) : pad glissable, cible de dépôt,
// cadre d'un pad, panneau de réserve.

/// Ce qu'un pad glissé devient au-dessus d'une touche ou d'une cellule : sa
/// taille et son rendu à cet endroit.
class PadDropPreview {
  final Size size;
  final Widget Function(BuildContext context, PadItem padItem) builder;

  const PadDropPreview({required this.size, required this.builder});
}

/// État d'un glisser de pad, partagé par la vue, ses pads glissables et ses
/// cibles. Notifiers plutôt que `setState` : reconstruire la vue au démarrage
/// du geste démonterait le `Draggable` en cours d'accrochage.
class PadDragState {
  /// Un pad est en cours de glisser.
  final ValueNotifier<bool> isDragging = ValueNotifier<bool>(false);

  /// Cible survolée par le pad glissé, `null` hors de toute touche / cellule.
  final ValueNotifier<PadDropPreview?> hover = ValueNotifier<PadDropPreview?>(
    null,
  );

  void dispose() {
    isDragging.dispose();
    hover.dispose();
  }
}

/// Taille d'une carte de la colonne de pads (et du pad glissé tant qu'il ne
/// survole aucune cible) : la largeur de la grille, bornée à une part de la vue.
Size padTrayCardSize({required double itemWidth, required double viewWidth}) {
  final width = math.min(itemWidth, viewWidth * kPadTrayMaxWidthFraction);
  return Size(width, width / 1.4);
}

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

/// Part de la largeur de la vue que la colonne de pads peut prendre au plus.
const double kPadTrayMaxWidthFraction = 0.3;

/// Colonne de droite : les pads du board qui ne sont pas dans la vue (sans
/// touche, ou pas posés), empilés les uns sous les autres dans l'ordre du board,
/// avec les mêmes cartes que la grille. Chacun se glisse d'ici vers une touche
/// ou une cellule. La colonne fait partie de la cible « lâcher hors d'une
/// touche » : y reposer un pad le retire de la vue.
class PadTray extends StatelessWidget {
  /// Pads à lister, déjà dans l'ordre d'affichage.
  final List<PadItem> pads;
  final Widget Function(BuildContext context, PadItem padItem) cardBuilder;
  final PadDragState drag;

  /// Taille d'une carte (voir [padTrayCardSize]).
  final Size cardSize;
  final double gap;
  final EdgeInsets padding;

  /// Libellé de section de la colonne (en majuscules).
  final String title;

  /// Texte quand plus aucun pad n'est hors de la vue.
  final String emptyMessage;

  const PadTray({
    super.key,
    required this.title,
    required this.emptyMessage,
    required this.pads,
    required this.cardBuilder,
    required this.drag,
    required this.cardSize,
    required this.gap,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: AppElevation.border(scheme)),
      ),
      child: SizedBox(
        width: cardSize.width + AppSpacing.md * 2,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.md,
            padding.top,
            AppSpacing.md,
            padding.bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.sectionLabel(context)),
              const SizedBox(height: AppSpacing.md),
              if (pads.isEmpty)
                Text(
                  emptyMessage,
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              for (var i = 0; i < pads.length; i++) ...[
                if (i > 0) SizedBox(height: gap),
                SizedBox(
                  key: ValueKey<int>(pads[i].pad.id),
                  width: cardSize.width,
                  height: cardSize.height,
                  child: DraggablePad(
                    padItem: pads[i],
                    enabled: true,
                    drag: drag,
                    cardBuilder: cardBuilder,
                    cardSize: cardSize,
                    child: cardBuilder(context, pads[i]),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Rend [child] glissable (donnée : l'id du pad) quand [enabled]. Le geste ne
/// s'accroche qu'après un déplacement (`ThresholdDraggable`), pour qu'un simple
/// clic continue de déclencher le pad.
///
/// Le pad suivi par le pointeur a l'allure de sa carte dans la grille
/// ([cardBuilder], à la taille [cardSize]) ; au-dessus d'une touche ou d'une
/// cellule ([PadDropZone]) il prend sa taille et son rendu.
class DraggablePad extends StatelessWidget {
  final PadItem padItem;
  final bool enabled;
  final PadDragState drag;
  final Widget child;

  /// Carte du pad dans la grille ; sans elle, le pad glissé n'est qu'une
  /// étiquette portant son nom.
  final Widget Function(BuildContext context, PadItem padItem)? cardBuilder;
  final Size cardSize;

  const DraggablePad({
    super.key,
    required this.padItem,
    required this.enabled,
    required this.drag,
    required this.cardSize,
    required this.child,
    this.cardBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final cardBuilder = this.cardBuilder;
    return ThresholdDraggable<int>(
      data: padItem.pad.id,
      onDragStarted: () => drag.isDragging.value = true,
      onDragEnd: (_) {
        drag.isDragging.value = false;
        drag.hover.value = null;
      },
      childWhenDragging: Opacity(opacity: 0.35, child: child),
      // Le pointeur reste au centre du pad, quelle que soit sa taille.
      dragAnchorStrategy: cardBuilder == null
          ? childDragAnchorStrategy
          : (draggable, context, position) =>
                Offset(cardSize.width / 2, cardSize.height / 2),
      feedback: Material(
        type: MaterialType.transparency,
        child: cardBuilder == null
            ? _DragLabel(padItem: padItem)
            : SizedBox.fromSize(
                size: cardSize,
                child: OverflowBox(
                  minWidth: 0,
                  minHeight: 0,
                  maxWidth: double.infinity,
                  maxHeight: double.infinity,
                  child: ValueListenableBuilder<PadDropPreview?>(
                    valueListenable: drag.hover,
                    builder: (context, preview, _) => SizedBox.fromSize(
                      size: preview?.size ?? cardSize,
                      child: preview == null
                          ? cardBuilder(context, padItem)
                          : preview.builder(context, padItem),
                    ),
                  ),
                ),
              ),
      ),
      child: child,
    );
  }
}

class _DragLabel extends StatelessWidget {
  final PadItem padItem;

  const _DragLabel({required this.padItem});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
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
    );
  }
}

/// Cible de dépôt d'un pad : un contour d'accent signale la cible survolée, et
/// le pad glissé y prend la forme donnée par [preview].
class PadDropZone extends StatelessWidget {
  final void Function(int padId) onDrop;
  final PadDragState drag;

  /// Rendu du pad une fois posé ici (même cadre que la touche ou la cellule).
  final Widget Function(BuildContext context, PadItem padItem) preview;
  final Widget child;

  const PadDropZone({
    super.key,
    required this.onDrop,
    required this.drag,
    required this.preview,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DragTarget<int>(
      onWillAcceptWithDetails: (_) {
        final size = context.size;
        if (size != null) {
          drag.hover.value = PadDropPreview(size: size, builder: preview);
        }
        return true;
      },
      onLeave: (_) => drag.hover.value = null,
      onAcceptWithDetails: (details) {
        drag.hover.value = null;
        onDrop(details.data);
      },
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

/// Hauteur minimale d'une touche ou d'une cellule compacte pour y poser une
/// rangée d'icônes d'action au-dessus du nom ; en dessous, seul le nom reste
/// (l'appui long / clic droit ouvre toujours les réglages).
const double kPadTileActionsMinHeight = 44;

/// Marges horizontales d'une tuile compacte (voir [PadTileBody]).
const double _kPadTileHorizontalInset = 10;

/// Largeur réservée au libellé d'une touche, en haut à gauche.
const double _kPadTileLabelWidth = 12;

/// Contenu d'un pad dans une touche ou une cellule compacte : [label] (la
/// touche) et icônes d'action en haut, nom en bas. Ces tuiles sont trop petites
/// pour toutes les actions de la carte de la grille : on garde celles qui servent
/// pendant le placement — l'écoute au casque ([onCue]) puis les réglages
/// ([onEdit]), autant que la largeur en permet —, pas la liste des sons ni la
/// suppression, qui restent sur la carte (voir décision 0050).
class PadTileBody extends StatelessWidget {
  final PadItem padItem;

  /// Libellé de la touche, en haut à gauche ; `null` pour une cellule.
  final String? label;
  final VoidCallback? onCue;
  final bool isCueActive;
  final VoidCallback? onEdit;

  const PadTileBody({
    super.key,
    required this.padItem,
    this.label,
    this.onCue,
    this.isCueActive = false,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = this.label;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Autant d'icônes que la largeur en laisse, l'écoute avant les réglages.
        final slots = constraints.maxHeight < kPadTileActionsMinHeight
            ? 0
            : ((constraints.maxWidth -
                          _kPadTileHorizontalInset -
                          (label == null ? 0 : _kPadTileLabelWidth)) /
                      PadActionIcons.targetSize)
                  .floor();
        final actions = PadActionIcons(
          padItem: padItem,
          onCue: onCue,
          isCueActive: isCueActive,
          onEdit: onEdit,
          maxCount: slots,
        );
        final showActions = !actions.isEmpty;
        return Padding(
          padding: const EdgeInsets.fromLTRB(6, 4, 4, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (label != null || showActions)
                Row(
                  children: [
                    if (label != null)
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
                    const Spacer(),
                    if (showActions) actions,
                  ],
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
      },
    );
  }
}
