import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/board_view.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/transport_icon.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/theme/skeleton.dart';
import '../../../../core/utils/layout_utils.dart';
import '../../domain/entities/sound_board.dart';
import '../providers/sampler_provider.dart';
import '../models/board_view_ui.dart';
import 'audio_vu_meter.dart';
import 'boxed_icon_button.dart';
import 'color_dot.dart';
import 'hover_icon_button.dart';
import 'waveform_mark_button.dart';
import '../../../../core/theme/stroke_icon.dart';

part 'sampler_boards_chrome.dart';

/// Barre d'AppBar mobile/tablette du sampler (hamburger ou sortie live, titre
/// de scène, stop / recherche).
class SamplerAppBar extends StatelessWidget implements PreferredSizeWidget {
  final SoundBoard? selectedBoard;
  final bool isPerformanceMode;
  final VoidCallback onOpenMenu;
  final VoidCallback onTogglePerformanceMode;
  final VoidCallback onQuickSearch;
  final Widget stopAllButton;

  const SamplerAppBar({
    super.key,
    required this.selectedBoard,
    required this.isPerformanceMode,
    required this.onOpenMenu,
    required this.onTogglePerformanceMode,
    required this.onQuickSearch,
    required this.stopAllButton,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      automaticallyImplyLeading: false,
      // Mêmes réglages que l'AppBar desktop : sans eux, le leading de 56 px et
      // les 16 px de `titleSpacing` par défaut laissent un espace mort avant le
      // nom de la scène.
      leadingWidth: 52,
      titleSpacing: 0,
      // En session live : la bascule étant la seule action du menu, le hamburger
      // cède la place à un bouton de sortie direct (un clic). Hors session, le
      // hamburger ouvre le tiroir (mode live / bibliothèque / paramètres).
      // `Center` : le `leading` d'une AppBar impose largeur ET hauteur serrées,
      // qui étireraient la zone de clic en rectangle 56×56. Centrée, elle garde
      // son carré de 44 px (zone de clic seulement : le glyphe garde la taille
      // par défaut, comme les autres icônes de la barre).
      leading: Center(
        child: isPerformanceMode
            ? LiveExitButton(onExit: onTogglePerformanceMode)
            : BoxedIconButton(
                icon: AppIcons.menu,
                tooltip: 'Menu',
                framed: false,
                size: 44,
                onPressed: onOpenMenu,
              ),
      ),
      // Même rendu que le sélecteur desktop (sans cadre, nom en
      // `onSurfaceVariant`), sans menu déroulant ni chevron.
      title: BoardTitleLabel(
        board: selectedBoard,
        framed: false,
        color: scheme.onSurfaceVariant,
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: AppElevation.border(scheme).color, height: 1),
      ),
      actions: [
        // Vumètre de sortie : uniquement là où la barre a la place (tablette+).
        if (context.deviceClass.isAtLeastTablet)
          const Center(child: AudioVuMeter()),
        stopAllButton,
        BoxedIconButton(
          icon: AppIcons.search,
          tooltip: 'Recherche rapide',
          framed: false,
          onPressed: onQuickSearch,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

// ---------- Bouton « Tout arrêter » (bruitages) ----------

/// Bouton panique : coupe d'un coup tous les pads non-musique en cours, sans
/// toucher au tapis musical. Absent tant qu'aucun bruitage ne joue.
class StopAllButton extends StatelessWidget {
  final SamplerNotifier notifier;

  const StopAllButton({super.key, required this.notifier});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: notifier,
      builder: (context, _) {
        // Rien à arrêter → bouton retiré de la barre (plutôt que grisé).
        if (!notifier.hasNonMusicSoundsPlaying) {
          return const SizedBox.shrink();
        }
        void handleTap() {
          unawaited(HapticFeedback.heavyImpact());
          unawaited(notifier.panicStop());
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Tooltip(
            message: isNativeDesktopPlatform()
                ? 'Tout arrêter (Échap)'
                : 'Tout arrêter',
            child: InkWell(
              borderRadius: AppRadius.radiusMd,
              onTap: handleTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: AppRadius.radiusMd,
                  border: Border.all(
                    color: scheme.error.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TransportIcon(
                      TransportGlyph.stop,
                      size: AppIconSize.md,
                      color: scheme.error,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Stop',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: scheme.error,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------- Icône « en direct » (voyant live pulsé) ----------

/// Icône + voyant rouge pulsé — même langage visuel que le badge ON AIR.
/// [baseIcon] permet de réutiliser le voyant sur différentes icônes (menu, masque).
class LiveModeActiveIcon extends StatefulWidget {
  final StrokeIconData baseIcon;

  const LiveModeActiveIcon({super.key}) : baseIcon = AppIcons.theater;

  @override
  State<LiveModeActiveIcon> createState() => _LiveModeActiveIconState();
}

class _LiveModeActiveIconState extends State<LiveModeActiveIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _pulse = Tween<double>(
      begin: 0.35,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.stop();
      _controller.value = 1.0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 24,
      height: 24,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          StrokeIcon(widget.baseIcon, color: scheme.error),
          Positioned(
            right: -2,
            top: -2,
            child: FadeTransition(
              opacity: _pulse,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: scheme.error,
                  shape: BoxShape.circle,
                  border: Border.all(color: scheme.surface, width: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------- AppBar desktop ----------

/// Barre d'AppBar desktop : menu hamburger, sélecteur de scène, stop / recherche.
class SamplerDesktopAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final SoundBoard? selectedBoard;
  final List<SoundBoard> boards;
  final bool isBoardsLoading;
  final Future<void> Function(SoundBoard board) onSelectBoard;
  final Future<void> Function() onCreateBoard;
  final Future<bool> Function(SoundBoard board, Offset position)
  onBoardContextMenu;
  final bool isPerformanceMode;
  final VoidCallback onTogglePerformanceMode;
  final Future<void> Function() onOpenLibrary;
  final Future<void> Function() onOpenSettings;
  final VoidCallback onQuickSearch;
  final Widget stopAllButton;
  final VoidCallback? onQuitApp;

  /// Vues de la scène qui s'affichent ici, la vue affichée et le choix d'une
  /// vue. Le sélecteur n'existe qu'avec deux vues ou plus : une scène à vue
  /// unique n'a rien à choisir (décision 0054).
  final List<BoardView> boardViews;
  final BoardView boardView;
  final ValueChanged<BoardView> onBoardViewChanged;

  /// Vues qu'on peut encore ajouter à la scène (vide en Mode Spectacle, où
  /// l'édition est verrouillée) : un bouton « + » les propose.
  final List<BoardView> addableViews;
  final ValueChanged<BoardView> onAddBoardView;

  const SamplerDesktopAppBar({
    super.key,
    required this.selectedBoard,
    required this.boards,
    required this.isBoardsLoading,
    required this.onSelectBoard,
    required this.onCreateBoard,
    required this.onBoardContextMenu,
    required this.isPerformanceMode,
    required this.onTogglePerformanceMode,
    required this.onOpenLibrary,
    required this.onOpenSettings,
    required this.onQuickSearch,
    required this.stopAllButton,
    required this.boardViews,
    required this.boardView,
    required this.onBoardViewChanged,
    required this.addableViews,
    required this.onAddBoardView,
    this.onQuitApp,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppBar(
      automaticallyImplyLeading: false,
      // Largeur resserrée sur celle du fond de survol (40px + 6px de marge de
      // chaque côté) : la valeur par défaut (56) laissait un espace mort avant
      // le sélecteur de scène. `titleSpacing: 0` retire l'espacement minimal
      // que l'AppBar impose sinon entre `leading` et `title`.
      leadingWidth: 52,
      titleSpacing: 0,
      // Menu hamburger : regroupe mode live / bibliothèque / paramètres. Toujours
      // accessible — c'est la seule porte de sortie du Mode Spectacle.
      // `Center` : sans lui, le `leading` serré étirerait le cadre du bouton.
      leading: Center(
        child: SamplerDesktopMenuButton(
          isPerformanceMode: isPerformanceMode,
          onTogglePerformanceMode: onTogglePerformanceMode,
          onOpenLibrary: onOpenLibrary,
          onOpenSettings: onOpenSettings,
          onQuitApp: onQuitApp,
        ),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BoardSceneSelector(
            boards: boards,
            selectedBoard: selectedBoard,
            isBoardsLoading: isBoardsLoading,
            onSelectBoard: onSelectBoard,
            onCreateBoard: onCreateBoard,
            onBoardContextMenu: onBoardContextMenu,
          ),
          // Vues de la scène, à côté de son nom : ce sont ses façons d'être vue.
          // Toutes restent visibles, comme le sélecteur de type de son de la
          // bibliothèque.
          if (boardViews.length > 1)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: SegmentedButton<BoardView>(
                showSelectedIcon: false,
                // Icônes seules, resserrées : le sélecteur ne doit pas
                // concurrencer le nom de la scène.
                style: SegmentedButton.styleFrom(
                  visualDensity: const VisualDensity(
                    horizontal: -3,
                    vertical: -3,
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  // Sélection neutre (blanc translucide) plutôt que l'accent.
                  selectedBackgroundColor: AppColors.borderStrong,
                  selectedForegroundColor: AppColors.text,
                ),
                segments: [
                  for (final view in boardViews)
                    ButtonSegment(
                      value: view,
                      icon: StrokeIcon(view.icon, size: 14),
                      tooltip: view.tooltip,
                    ),
                ],
                selected: {boardView},
                onSelectionChanged: (selection) =>
                    onBoardViewChanged(selection.first),
              ),
            ),
          if (addableViews.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: _AddBoardViewButton(
                views: addableViews,
                onAdd: onAddBoardView,
              ),
            ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(color: AppElevation.border(scheme).color, height: 1),
      ),
      actions: [
        stopAllButton,
        BoxedIconButton(
          icon: AppIcons.search,
          tooltip: 'Recherche rapide (Ctrl+F)',
          framed: false,
          onPressed: onQuickSearch,
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Bouton « + » de la barre : propose les vues que la scène n'a pas encore.
/// Menu ouvert par `showMenu` sous le bouton, comme le menu hamburger.
class _AddBoardViewButton extends StatelessWidget {
  final List<BoardView> views;
  final ValueChanged<BoardView> onAdd;

  const _AddBoardViewButton({required this.views, required this.onAdd});

  Future<void> _openMenu(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final button = context.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(
          Offset(0, button.size.height + 8),
          ancestor: overlay,
        ),
        button.localToGlobal(
          button.size.bottomRight(const Offset(0, 8)),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );
    final chosen = await showMenu<BoardView>(
      context: context,
      position: position,
      popUpAnimationStyle: AnimationStyle.noAnimation,
      items: [
        PopupMenuItem<BoardView>(
          enabled: false,
          height: AppMenu.itemHeight,
          padding: AppMenu.itemPadding,
          child: Text(
            'AJOUTER UNE VUE',
            style: AppTextStyles.sectionLabel(context),
          ),
        ),
        for (final view in views)
          PopupMenuItem<BoardView>(
            value: view,
            height: AppMenu.itemHeight,
            padding: AppMenu.itemPadding,
            child: Row(
              children: [
                StrokeIcon(
                  view.icon,
                  size: AppIconSize.sm,
                  color: scheme.onSurface,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(view.label),
              ],
            ),
          ),
      ],
    );
    if (chosen != null) onAdd(chosen);
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => BoxedIconButton(
        icon: AppIcons.add,
        tooltip: 'Ajouter une vue à cette scène',
        size: 28,
        onPressed: () => unawaited(_openMenu(context)),
      ),
    );
  }
}

// ---------- Menu hamburger (desktop) ----------

/// Menu déroulant desktop regroupant, dans l'ordre : bascule du mode live,
/// gestion de bibliothèque, paramètres. En Mode Spectacle, seul « Quitter le
/// mode live » reste proposé (préserve le verrouillage anti-modif du live) et
/// l'icône reprend le voyant rouge pulsé « en direct ».
class SamplerDesktopMenuButton extends StatelessWidget {
  final bool isPerformanceMode;
  final VoidCallback onTogglePerformanceMode;
  final Future<void> Function() onOpenLibrary;
  final Future<void> Function() onOpenSettings;
  final VoidCallback? onQuitApp;

  const SamplerDesktopMenuButton({
    super.key,
    required this.isPerformanceMode,
    required this.onTogglePerformanceMode,
    required this.onOpenLibrary,
    required this.onOpenSettings,
    this.onQuitApp,
  });

  /// Ouvre le menu via `showMenu` positionné sous le bouton, plutôt que de
  /// passer par `PopupMenuButton.child` : ce dernier imbriquerait son propre
  /// `InkWell`/`Tooltip` autour de [BoxedIconButton], qui les fournit déjà —
  /// deux calques de retour visuel superposés pour une seule action.
  Future<void> _openMenu(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final quitApp = onQuitApp;

    final button = context.findRenderObject()! as RenderBox;
    final overlay =
        Overlay.of(context).context.findRenderObject()! as RenderBox;
    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(
          Offset(0, button.size.height + 8),
          ancestor: overlay,
        ),
        button.localToGlobal(
          button.size.bottomRight(const Offset(0, 8)),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final value = await showMenu<String>(
      context: context,
      position: position,
      popUpAnimationStyle: AnimationStyle.noAnimation,
      items: [
        PopupMenuItem<String>(
          value: 'live',
          height: AppMenu.itemHeight,
          padding: AppMenu.itemPadding,
          child: Row(
            children: [
              StrokeIcon(
                AppIcons.theater,
                size: AppIconSize.md,
                color: scheme.onSurface,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text('Démarrer une session live'),
            ],
          ),
        ),
        PopupMenuItem<String>(
          value: 'library',
          height: AppMenu.itemHeight,
          padding: AppMenu.itemPadding,
          child: Row(
            children: [
              StrokeIcon(
                AppIcons.library,
                size: AppIconSize.md,
                color: scheme.onSurface,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text('Gérer la bibliothèque'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'settings',
          height: AppMenu.itemHeight,
          padding: AppMenu.itemPadding,
          child: Row(
            children: [
              StrokeIcon(
                AppIcons.settings,
                size: AppIconSize.md,
                color: scheme.onSurface,
              ),
              const SizedBox(width: AppSpacing.sm),
              const Text('Paramètres'),
            ],
          ),
        ),
        // Fourni uniquement en plein écran : la fenêtre n'a alors plus de barre
        // de titre ni de bouton de fermeture natif pour quitter l'app.
        if (quitApp != null)
          PopupMenuItem<String>(
            value: 'quit',
            height: AppMenu.itemHeight,
            padding: AppMenu.itemPadding,
            child: Row(
              children: [
                StrokeIcon(
                  AppIcons.logout,
                  size: AppIconSize.md,
                  color: scheme.onSurface,
                ),
                const SizedBox(width: AppSpacing.sm),
                const Text('Quitter'),
              ],
            ),
          ),
      ],
    );

    if (!context.mounted || value == null) return;
    switch (value) {
      case 'live':
        onTogglePerformanceMode();
      case 'library':
        unawaited(onOpenLibrary());
      case 'settings':
        unawaited(onOpenSettings());
      case 'quit':
        quitApp?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    // En session live : la bascule étant la seule action disponible, on remplace
    // le menu par un bouton de sortie direct (un clic).
    if (isPerformanceMode) {
      return LiveExitButton(onExit: onTogglePerformanceMode);
    }

    return Builder(
      builder: (buttonContext) {
        return WaveformMarkButton(
          tooltip: 'Menu',
          onPressed: () => unawaited(_openMenu(buttonContext)),
        );
      },
    );
  }
}

/// Bouton de sortie de session live : voyant rouge pulsé « en direct » sur le
/// masque de théâtre, action en un clic. Remplace le menu quand la session est
/// active (la sortie est alors la seule action pertinente).
class LiveExitButton extends StatelessWidget {
  final VoidCallback onExit;

  const LiveExitButton({super.key, required this.onExit});

  @override
  Widget build(BuildContext context) {
    return HoverIconButton(
      tooltip: 'Quitter la session live',
      onPressed: onExit,
      builder: (_, _) => const LiveModeActiveIcon(),
    );
  }
}

// ---------- Sélecteur de scène (desktop) ----------

/// Menu déroulant desktop pour choisir / créer une scène.
