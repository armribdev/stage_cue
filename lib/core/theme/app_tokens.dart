import 'package:material_ui/material_ui.dart';

/// Échelle de rayons harmonisée — sobre, desktop-first.
///
/// Valeurs intentionnellement basses : on évite le look "app mobile arrondie"
/// au profit d'un rendu d'outil pro (proche VS Code / Figma / Linear).
abstract final class AppRadius {
  /// Petits éléments : chips, badges, barres de progression.
  static const double xs = 2;

  /// Champs de saisie, boutons, petites cartes.
  static const double sm = 4;

  /// Cartes standard, tuiles de liste.
  static const double md = 6;

  /// Conteneurs majeurs : dialogues, modales, panneaux, pads.
  static const double lg = 8;

  static const BorderRadius radiusXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(lg));

  /// Rayon des pads du sampler — aligné sur [lg], remplace l'ancienne valeur
  /// (14) codée en dur qui détonnait avec le reste de l'échelle.
  static const double pad = lg;
  static const BorderRadius radiusPad = radiusLg;
}

/// Palette "Console Linear" — surfaces neutres quasi noires, un seul accent
/// violet, pas de couleur "Google". Valeurs exactes (pas dérivées d'un seed)
/// pour un rendu maîtrisé, cohérent avec la maquette validée.
abstract final class AppColors {
  static const Color bg = Color(0xFF0B0B0E);
  static const Color surface = Color(0xFF14151B);
  static const Color surface2 = Color(0xFF1B1C24);

  static const Color border = Color(0x17FFFFFF); // rgba(255,255,255,.09)
  static const Color borderStrong = Color(0x2EFFFFFF); // rgba(255,255,255,.18)

  static const Color text = Color(0xFFEDEDF1);
  static const Color textDim = Color(0xFF8B8D98);
  static const Color textFaint = Color(0xFF54565F);

  static const Color accent = Color(0xFF6E56CF);
  static const Color accentSoft = Color(0x296E56CF); // rgba(110,86,207,.16)
  static const Color accentLine = Color(0x806E56CF); // rgba(110,86,207,.5)

  static const Color success = Color(0xFF4CC38A);
  static const Color danger = Color(0xFFE5484D);
  static const Color warn = Color(0xFFE8A23B);
}

/// Réduction typographique appliquée sur poste desktop.
///
/// L'échelle Material par défaut (et nos propres tailles) reste pensée pour
/// une consultation tactile à bout de bras ; devant un écran de bureau, à
/// distance normale, souris/clavier en main, elle paraît surdimensionnée.
/// Appliqué globalement via `MaterialApp.builder` (voir `core/app/app.dart`)
/// selon `context.prefersDesktopUi` — jamais codé en dur par écran.
abstract final class AppTypography {
  static const double desktopFontScale = 0.88;

  /// Approche des lettres (px) des titres de 15 à 18 px (modales, dialogues,
  /// barres) : un titre gras en Manrope à approche neutre paraît lâche.
  /// Ne s'applique pas au corps de texte ni aux libellés de section.
  static const double titleLetterSpacing = -0.2;
}

/// Styles de texte partagés de la direction "Console Linear".
abstract final class AppTextStyles {
  /// Libellé de section (cartes "Réglages", en-têtes Paramètres) — capitales
  /// espacées et discrètes plutôt qu'un gros titre de Card générique M3.
  /// Le texte doit être passé en majuscules par l'appelant (`.toUpperCase()`).
  static TextStyle sectionLabel(BuildContext context) => TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.8,
    color: Theme.of(context).colorScheme.onSurfaceVariant,
  );
}

/// Tailles d'icône. Les glyphes Lucide sont dessinés sur une grille de 24 :
/// à 100 % d'échelle, une taille quelconque (13, 14, 18…) pose les traits
/// entre deux pixels et l'icône paraît crénelée. Se limiter à cette échelle.
abstract final class AppIconSize {
  /// Icône en ligne avec du texte, bouton compact, méta.
  static const double sm = 16;

  /// Icône autonome (bouton d'icône, en-tête).
  static const double md = 20;

  /// Icône mise en avant.
  static const double lg = 24;
}

/// Familles de police de la direction "Console Linear" — Manrope pour
/// l'interface, JetBrains Mono pour tout affichage technique (durées,
/// compteurs, chemins, identifiants). Bundlées en assets locaux : pas de
/// dépendance réseau, l'app doit rester utilisable backstage hors ligne.
abstract final class AppFonts {
  static const String ui = 'Manrope';
  static const String mono = 'JetBrains Mono';

  /// Applique la police technique à un style existant (durées, compteurs…).
  static TextStyle monoStyle(TextStyle base) => base.copyWith(
    fontFamily: mono,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// Échelle d'espacement harmonisée — remplace les `EdgeInsets` à valeurs
/// magiques répétées dans les écrans et widgets.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

/// Densité des menus contextuels (`PopupMenuButton`/`showMenu`) — les
/// valeurs Material par défaut (item de 48px de haut, ouverture en
/// fade/scale) sont pensées pour du tactile et détonnent en usage
/// souris/clavier. À passer explicitement sur chaque `PopupMenuItem`
/// (`height`/`padding`) et chaque `PopupMenuButton`/`showMenu`
/// (`popUpAnimationStyle: AnimationStyle.noAnimation`) — pas de levier
/// global côté thème pour la hauteur des items.
abstract final class AppMenu {
  static const double itemHeight = 32;
  static const EdgeInsets itemPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
  );
}

/// Comment les surfaces se distinguent les unes des autres.
///
/// Au lieu d'élévations Material 3 prononcées (ombres marquées), on privilégie
/// des bordures fines en `outlineVariant` pour un rendu plus plat et net,
/// cohérent avec une interface desktop dense.
abstract final class AppElevation {
  /// Largeur de bordure standard pour délimiter une surface.
  static const double borderWidth = 1.0;

  /// Opacité de la bordure sur `colorScheme.outlineVariant` (hairline —
  /// `AppColors.border`, en supposant `outlineVariant` blanc opaque).
  static const double borderOpacity = 0.09;

  /// Opacité de la bordure renforcée (`AppColors.borderStrong`) — pointillés
  /// des emplacements vides, séparateurs sur survol.
  static const double borderOpacityStrong = 0.18;

  /// Opacité du liseré lumineux d'1 px en haut d'un panneau (voir
  /// [AppPanelBorder]), au centre de l'arête.
  static const double topHighlightOpacity = 0.14;

  /// Bordure standard — à utiliser sur cartes, panneaux, champs en repos.
  static BorderSide border(ColorScheme scheme) => BorderSide(
    color: scheme.outlineVariant.withValues(alpha: borderOpacity),
    width: borderWidth,
  );

  /// Bordure renforcée — pointillés, séparateurs marqués, états survolés.
  static BorderSide borderStrong(ColorScheme scheme) => BorderSide(
    color: scheme.outlineVariant.withValues(alpha: borderOpacityStrong),
    width: borderWidth,
  );

  /// Bordure mise en avant — focus, sélection, survol actif.
  static BorderSide emphasizedBorder(ColorScheme scheme) =>
      BorderSide(color: scheme.primary, width: 1.4);
}

/// Contour d'un panneau surélevé (dialogue, menu, carte d'item) : le hairline
/// standard [AppElevation.border] plus un liseré lumineux d'1 px sur l'arête
/// haute, qui s'estompe vers les coins. C'est lui — pas une ombre — qui
/// détache le panneau du fond, dont `surface2` reste proche.
///
/// Se pose comme `shape` d'un composant thémé (`dialogTheme`, `cardTheme`,
/// `popupMenuTheme`) : le liseré suit alors tous les usages sans code local.
class AppPanelBorder extends RoundedRectangleBorder {
  const AppPanelBorder({super.borderRadius, super.side});

  /// Panneau standard : hairline + liseré, au rayon donné.
  factory AppPanelBorder.standard(ColorScheme scheme, BorderRadius radius) =>
      AppPanelBorder(borderRadius: radius, side: AppElevation.border(scheme));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    super.paint(canvas, rect, textDirection: textDirection);
    if (side.style == BorderStyle.none) return;

    final radius = borderRadius.resolve(textDirection).topLeft.x;
    final y = rect.top + side.width / 2;
    final line = Rect.fromLTRB(rect.left + radius, y, rect.right - radius, y);
    if (line.width <= 0) return;
    final lit = Colors.white.withValues(
      alpha: AppElevation.topHighlightOpacity,
    );
    canvas.drawLine(
      line.topLeft,
      line.topRight,
      Paint()
        ..strokeWidth = side.width
        ..shader = LinearGradient(
          colors: [lit.withValues(alpha: 0), lit, lit.withValues(alpha: 0)],
        ).createShader(line),
    );
  }

  @override
  AppPanelBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => AppPanelBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  AppPanelBorder scale(double t) =>
      AppPanelBorder(side: side.scale(t), borderRadius: borderRadius * t);
}
