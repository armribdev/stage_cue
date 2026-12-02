/// Grille de la vue « Libre » (décision 0055) : une cellule par pad, 1 × 1.
library;

/// Bornes et valeur initiale de la taille d'une grille libre, en cellules.
const int kFreeGridMin = 1;
const int kFreeGridMax = 12;
const int kFreeGridDefaultCols = 6;
const int kFreeGridDefaultRows = 4;

/// Cellule d'une grille libre, 0-based.
typedef FreeCell = ({int col, int row});

/// Ramène une taille dans les bornes : un snapshot venu d'ailleurs ne doit pas
/// pouvoir dessiner une grille vide ou démesurée.
int clampFreeGridSide(int side) => side.clamp(kFreeGridMin, kFreeGridMax);

/// Vrai si [cell] tient dans une grille de [cols] × [rows].
bool freeCellFits(FreeCell cell, int cols, int rows) =>
    cell.col >= 0 && cell.col < cols && cell.row >= 0 && cell.row < rows;

/// Refus de réduire la grille : [padIds] sont posés hors de la taille demandée.
/// Rien n'est déplacé, l'appelant l'affiche (décision 0055).
class FreeGridResizeRefused implements Exception {
  final List<int> padIds;
  const FreeGridResizeRefused(this.padIds);

  @override
  String toString() => 'FreeGridResizeRefused($padIds)';
}
