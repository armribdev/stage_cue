import '../../domain/entities/free_grid.dart';
import '../providers/sampler_provider.dart';

/// Répartition des pads d'un board entre les cellules de la vue « Libre » et la
/// réserve (décision 0055).
class FreePlacement {
  /// Pad posé sur chaque cellule de la grille.
  final Map<FreeCell, PadItem> onCells;

  /// Pads qui ne sont sur aucune cellule : pas posés, hors de la taille
  /// courante, ou cellule déjà prise par un autre pad. La vue les montre dans
  /// la réserve et les propose dans le menu d'une cellule vide.
  final List<PadItem> loose;

  const FreePlacement({required this.onCells, required this.loose});
}

/// Pose chaque pad sur sa cellule. En cas de collision (deux pads, même
/// cellule — une synchro d'un appareil en retard peut la créer), le **premier**
/// dans l'ordre de [pads] garde la cellule ; l'autre tombe dans la réserve.
/// Même règle pour un pad hors de la grille `cols × rows`.
FreePlacement placePadsOnCells(Iterable<PadItem> pads, int cols, int rows) {
  final onCells = <FreeCell, PadItem>{};
  final loose = <PadItem>[];
  for (final item in pads) {
    final cell = item.pad.freeCell;
    if (cell != null &&
        freeCellFits(cell, cols, rows) &&
        !onCells.containsKey(cell)) {
      onCells[cell] = item;
    } else {
      loose.add(item);
    }
  }
  return FreePlacement(onCells: onCells, loose: loose);
}

/// Changements de cellules (`padId → cellule`, `null` = renvoyer à la réserve)
/// à appliquer quand [dragged] est déposé sur [target] (`null` : lâché hors
/// d'une cellule, il retourne à la réserve). Vide si le dépôt ne change rien.
///
/// Sur une cellule occupée, les deux pads **échangent** leurs places : le pad
/// délogé prend l'ancienne cellule du pad déposé. Si celui-ci n'était sur aucune
/// cellule (réserve), le pad délogé retourne à la réserve — lui donner une
/// cellule que le pad déposé ne détenait pas créerait une collision.
Map<int, FreeCell?> planFreeDrop({
  required PadItem dragged,
  required FreeCell? target,
  required FreePlacement placement,
}) {
  final padId = dragged.pad.id;
  final current = dragged.pad.freeCell;

  if (target == null) {
    return current == null ? const {} : {padId: null};
  }

  final holder = placement.onCells[target];
  if (holder != null && holder.pad.id == padId) return const {};

  final changes = <int, FreeCell?>{padId: target};
  if (holder != null) {
    final wasOnCell = current != null && placement.onCells[current] == dragged;
    changes[holder.pad.id] = wasOnCell ? current : null;
  }
  return changes;
}
