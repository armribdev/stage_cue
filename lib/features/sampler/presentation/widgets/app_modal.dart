import 'dart:math' show min;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/layout_utils.dart';
import '../../../../core/theme/app_dialog.dart';
import '../../../../core/theme/stroke_icon.dart';

/// Constantes partagées pour modales et petits dialogues.
abstract final class AppModalStyle {
  static const double inset = 24;
  static const double padding = 16;
  static const double maxWidth = 520;
  static const double maxHeight = 720;
}

/// Ouvre une modale centrée (tablette / desktop) ou une page (téléphone).
Future<void> openAdaptiveScreen({
  required BuildContext context,
  required Widget Function({required bool isModal}) builder,
}) async {
  if (preferModalPresentation(context)) {
    await showAppModal<void>(context: context, child: builder(isModal: true));
    return;
  }

  await Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (context) => builder(isModal: false)),
  );
}

Future<T?> showAppModal<T>({
  required BuildContext context,
  required Widget child,
  bool barrierDismissible = true,
}) {
  final size = MediaQuery.sizeOf(context);
  return showAppDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) {
      return Dialog(
        alignment: Alignment.center,
        insetPadding: const EdgeInsets.all(AppModalStyle.inset),
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: min(AppModalStyle.maxWidth, size.width - 48),
            maxHeight: min(AppModalStyle.maxHeight, size.height - 56),
          ),
          child: child,
        ),
      );
    },
  );
}

/// En-tête + corps pour une modale pleine (paramètres, bibliothèque Drive…).
class AppModalShell extends StatelessWidget {
  const AppModalShell({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.onClose,
    this.footer,
  });

  static const double _headerHeight = 52;

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final VoidCallback? onClose;

  /// Barre d'actions fixe en bas de la modale (ex. Annuler/Enregistrer).
  /// Rendue hors de la zone défilante — jamais à l'intérieur d'un `Expanded`
  /// ajouté par l'appelant, ce qui a déjà produit un pied de page invisible
  /// (double `Expanded`/`Flexible` imbriqué sans hauteur bornée claire).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final modalActions = actions ?? const <Widget>[];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppModalStyle.padding,
          ),
          child: SizedBox(
            height: _headerHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: AppTypography.titleLetterSpacing,
                      ),
                    ),
                  ),
                ),
                for (var i = 0; i < modalActions.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  modalActions[i],
                ],
                if (modalActions.isNotEmpty) const SizedBox(width: 12),
                IconButton(
                  onPressed: onClose ?? () => Navigator.of(context).pop(),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(
                    width: 34,
                    height: 34,
                  ),
                  icon: const StrokeIcon(AppIcons.close, size: AppIconSize.sm),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1),
        Flexible(fit: FlexFit.loose, child: body),
        ?footer,
      ],
    );
  }
}

/// Carte cliquable avec icône, titre, sous-titre et chevron.
class AppNavigationCard extends StatelessWidget {
  const AppNavigationCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final StrokeIconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppModalStyle.padding,
            vertical: 12,
          ),
          child: Row(
            children: [
              StrokeIcon(icon, color: scheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              StrokeIcon(AppIcons.chevronRight, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

/// Option de choix dans un dialogue (ex. dossier local / Drive).
class AppChoiceOption extends StatelessWidget {
  const AppChoiceOption({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.vertical = false,
  });

  final StrokeIconData icon;
  final String label;
  final VoidCallback onTap;

  /// Disposition « carrée » : icône au-dessus, label centré en dessous.
  /// Pensée pour deux options côte à côte (chacune dans un [Expanded]).
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: vertical
            ? _buildVertical(context, scheme)
            : _buildHorizontal(context, scheme),
      ),
    );
  }

  Widget _buildHorizontal(BuildContext context, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppModalStyle.padding,
        vertical: 14,
      ),
      child: Row(
        children: [
          StrokeIcon(icon, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVertical(BuildContext context, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StrokeIcon(icon, color: scheme.primary, size: 32),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
