import 'package:material_ui/material_ui.dart';

import '../../../data/repositories/sound_repository.dart';
import '../../../domain/entities/sound.dart';
import '../../providers/sampler_provider.dart';

// ── Modes ─────────────────────────────────────────────────────────────────────

sealed class SoundPickerMode {
  const SoundPickerMode();
}

/// Recherche-éclair (Ctrl+F) : jouer le son (clic / Entrée), l'écouter en
/// aperçu (bouton de ligne) ou le préparer sur le plateau (bouton de droite).
final class QuickSearchMode extends SoundPickerMode {
  /// Filtre de type pré-appliqué (Ctrl+G/H/J) — modifiable ensuite via les chips.
  final SoundType? initialTypeFilter;

  const QuickSearchMode({this.initialTypeFilter});
}

/// Sélecteur de musique : joue ou met en file d'attente.
final class MusicPickerMode extends SoundPickerMode {
  /// `true` (bouton lecture de la régie) : la musique choisie part tout de
  /// suite et le sélecteur se ferme. `false` (« Ajouter à la file ») : mise
  /// en file, le sélecteur reste ouvert pour en ajouter d'autres.
  final bool playNow;

  const MusicPickerMode({this.playNow = false});
}

/// Sélecteur d'ambiance de la régie : l'ambiance choisie part tout de suite
/// (fondu enchaîné avec celle en cours) et le sélecteur se ferme.
final class AmbiancePickerMode extends SoundPickerMode {
  const AmbiancePickerMode();
}

/// Sélecteur de sons pour un pad existant, un nouveau pad brouillon, ou une
/// simple liste d'ids ([onSelectionChanged], ex. l'éditeur d'un multipad
/// enregistré, qui n'a pas de pad).
final class PadPickerMode extends SoundPickerMode {
  final int? padId;
  final int? draftPadId;

  /// Liste d'ids modifiée en place par le sélecteur (brouillon, ou sélection
  /// libre quand [onSelectionChanged] est fourni).
  final List<int>? draftSelectedIds;
  final VoidCallback? onPadUpdated;

  /// Appelé après chaque ajout ou retrait dans [draftSelectedIds], à la place
  /// de la mise à jour du pad brouillon.
  final VoidCallback? onSelectionChanged;

  const PadPickerMode({
    this.padId,
    this.draftPadId,
    this.draftSelectedIds,
    this.onPadUpdated,
    this.onSelectionChanged,
  }) : assert(
         padId != null ||
             draftPadId != null ||
             (draftSelectedIds != null && onSelectionChanged != null),
         'padId, draftPadId ou une sélection avec rappel requis',
       );
}

/// Parcours de la bibliothèque : ajoute un son au plateau courant.
/// Équivalent de SoundLibraryScreen pour les contextes avec SamplerNotifier.
final class LibraryMode extends SoundPickerMode {
  const LibraryMode();
}

/// Gestion de la bibliothèque : écran plein écran. Large (tablette/desktop) :
/// sons à gauche, formulaire d'édition du son sélectionné à droite. Étroit
/// (mobile) : le tap ouvre la page d'édition.
final class ManageMode extends SoundPickerMode {
  final SoundRepository repository;

  const ManageMode({required this.repository});
}

/// Sélecteur de variante d'un multipad : choisir précisément quel son parmi
/// ceux déjà assignés au pad va être joué. Liste courte et déjà connue → pas
/// de recherche ni de filtres, contrairement aux autres modes.
final class PadVariantMode extends SoundPickerMode {
  final PadItem padItem;

  const PadVariantMode({required this.padItem});
}
