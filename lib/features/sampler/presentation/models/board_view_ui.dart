import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/stroke_icon.dart';
import '../../../../core/utils/layout_utils.dart';
import '../../domain/entities/board_view.dart';

/// Présentation d'une [BoardView] : libellé, icône, disponibilité sur l'appareil.
extension BoardViewUi on BoardView {
  String get label => switch (this) {
    BoardView.grid => 'Grille',
    BoardView.keyboard => 'Clavier',
    BoardView.free => 'Libre',
  };

  String get tooltip => 'Vue ${label.toLowerCase()}';

  StrokeIconData get icon => switch (this) {
    BoardView.grid => AppIcons.viewGrid,
    BoardView.keyboard => AppIcons.keyboard,
    BoardView.free => AppIcons.viewFree,
  };

  /// Vrai si la vue peut s'afficher ici. Les touches n'existent que sur poste
  /// desktop natif : ailleurs la vue clavier n'aurait que des touches mortes.
  bool get isAvailableHere =>
      this != BoardView.keyboard || isNativeDesktopPlatform();
}
