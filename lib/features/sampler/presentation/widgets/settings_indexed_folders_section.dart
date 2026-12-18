import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/database/database.dart' as db;
import '../../../../core/platform/saf_directory_bridge.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/indexed_folder_labels.dart';
import '../../../../core/utils/sync_time_label.dart';
import '../../data/models/indexing_progress.dart';
import '../../data/repositories/library_repository.dart';
import '../../domain/entities/library.dart' as domain;
import '../../../../core/sync/auto_sync_coordinator.dart'
    show LibraryPassOutcome, SyncPassStage;
import 'boxed_icon_button.dart';
import 'settings_layout.dart';
import '../../../../core/theme/stroke_icon.dart';

part 'settings_indexed_folders_rows.dart';

/// Élément de la liste « Éléments indexés » (dossier local ou bibliothèque Drive).
class IndexedFolderItem {
  const IndexedFolderItem.local(this.watchedPath) : library = null;

  const IndexedFolderItem.drive(this.library) : watchedPath = null;

  final db.WatchedPath? watchedPath;
  final domain.Library? library;

  bool get isLocal => watchedPath != null;

  DateTime get addedAt => isLocal ? watchedPath!.addedAt : library!.createdAt;
}

/// Section « Éléments indexés » : liste des dossiers locaux/Drive + pied base.
///
/// L'orchestration OAuth / synchro / confirmations reste dans [SettingsScreen] ;
/// ce widget ne reçoit que les données affichables et des callbacks d'action.
class SettingsIndexedFoldersSection extends StatelessWidget {
  const SettingsIndexedFoldersSection({
    super.key,
    required this.items,
    required this.labelsForItem,
    required this.progressForItem,
    required this.offlineCounts,
    required this.libraryRepository,
    required this.soundCount,
    required this.dbSizeLabel,
    required this.networkAllowed,
    required this.autoSyncPaused,
    required this.refreshingLibraryIds,
    required this.passOutcomes,
    required this.passStages,
    required this.conflictLibraryId,
    required this.onRefresh,
    required this.onRefreshLibrary,
    required this.onResolveConflict,
    required this.onAddFolder,
    required this.onShowDatabaseState,
    required this.onRemoveLocal,
    required this.onRemoveDrive,
    required this.onDownloadAll,
    required this.onToggleAutoDownload,
  });

  final List<IndexedFolderItem> items;
  final IndexedFolderLabels Function(IndexedFolderItem item) labelsForItem;
  final IndexingProgress Function(IndexedFolderItem item) progressForItem;
  final Map<int, ({int available, int total})> offlineCounts;
  final LibraryRepository libraryRepository;
  final int soundCount;
  final String dbSizeLabel;

  /// Le mode réseau autorise la synchro : sinon l'actualisation est grisée,
  /// avec la raison en infobulle plutôt qu'un refus après coup.
  final bool networkAllowed;

  /// Mode Spectacle : la synchro **automatique** (veille, push) est suspendue.
  /// L'actualisation manuelle, geste explicite, reste possible.
  final bool autoSyncPaused;

  /// Bibliothèques visées par la passe manuelle en cours (vide : aucune passe).
  /// Chacune l'indique par un spinner sur sa ligne ; le bouton d'actualisation,
  /// lui, ne change pas d'aspect.
  final Set<int> refreshingLibraryIds;

  /// Bilan de la dernière passe par bibliothèque (clé : `Library.id`) : ce qui
  /// a changé, ou l'échec avec « Réessayer » (qui relance [onRefreshLibrary]).
  final Map<int, LibraryPassOutcome> passOutcomes;

  /// Étape en cours de la passe, par bibliothèque. Une bibliothèque sans entrée
  /// n'a pas été atteinte (ou la passe rejointe n'a rien remonté) : libellé
  /// générique.
  final Map<int, SyncPassStage> passStages;

  /// Bibliothèque dont le dernier push est en conflit (choix utilisateur requis).
  final int? conflictLibraryId;

  /// Actualise toutes les bibliothèques Drive. Le bouton n'existe que s'il y en
  /// a au moins une.
  final VoidCallback onRefresh;

  /// Actualise une seule bibliothèque (clic sur sa date de synchro).
  final void Function(domain.Library library) onRefreshLibrary;
  final void Function(domain.Library library) onResolveConflict;
  final VoidCallback onAddFolder;
  final VoidCallback onShowDatabaseState;
  final void Function(db.WatchedPath watchedPath) onRemoveLocal;
  final void Function(domain.Library library) onRemoveDrive;
  final void Function(domain.Library library) onDownloadAll;
  final void Function(domain.Library library) onToggleAutoDownload;

  /// Hauteur réservée pour la zone statut : méta (repos) ou barre + libellé
  /// (activité), sans que le passage de l'un à l'autre ne change la hauteur.
  static const double _statusSlotHeight = 30;

  /// Une passe manuelle tourne : pas de seconde en parallèle.
  bool get _isRefreshing => refreshingLibraryIds.isNotEmpty;

  /// Une actualisation est lançable : réseau autorisé et aucune passe en cours.
  bool get _canRefresh => networkAllowed && !_isRefreshing;

  /// Marge intérieure des infos de la ligne méta : c'est elle qui dessine le
  /// fond de survol autour du texte. Appliquée aussi quand l'info n'est pas
  /// cliquable, pour que la mise en page ne bouge pas quand elle le devient.
  static const EdgeInsets _metaPadding = EdgeInsets.symmetric(
    horizontal: 6,
    vertical: 3,
  );

  /// Info de la ligne méta, cliquable si [onTap] est fourni (sans cadre ni
  /// ripple, infobulle et curseur main). `onTap` nul : même encombrement,
  /// aucune interaction.
  Widget _metaInfo({
    required Widget child,
    String? tooltip,
    VoidCallback? onTap,
  }) {
    if (onTap == null) return Padding(padding: _metaPadding, child: child);
    return Tooltip(
      message: tooltip ?? '',
      child: InkWell(
        borderRadius: AppRadius.radiusSm,
        onTap: onTap,
        child: Padding(padding: _metaPadding, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsSectionHeader(
          icon: AppIcons.folders,
          title: 'Éléments indexés',
          trailing: [
            if (items.any((item) => !item.isLocal)) _buildRefreshButton(),
            BoxedIconButton(
              icon: AppIcons.add,
              tooltip: 'Ajouter un dossier',
              framed: false,
              compact: true,
              onPressed: onAddFolder,
            ),
          ],
        ),
        _buildSuspendedLine(context),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
          _buildEmptyIndexedState(context)
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) => const Divider(height: 17),
            itemBuilder: (context, index) =>
                _buildIndexedItemRow(context, items[index]),
          ),
        _buildDatabaseSummaryFooter(context),
      ],
    );
  }

  /// Pourquoi la synchro automatique ne tourne pas, quand elle ne tourne pas.
  /// Une ligne d'état et non un toast : la raison doit rester lisible tant
  /// qu'elle dure, y compris au toucher où l'infobulle du bouton n'existe pas.
  /// Muette sans bibliothèque Drive (rien à suspendre) ; l'app en arrière-plan
  /// n'y figure pas — cet écran n'est visible qu'au premier plan.
  Widget _buildSuspendedLine(BuildContext context) {
    if (!items.any((item) => !item.isLocal)) return const SizedBox.shrink();
    final (StrokeIconData icon, String label)? reason = !networkAllowed
        ? (AppIcons.cloudOff, 'Mode hors ligne · synchronisation désactivée')
        : autoSyncPaused
        ? (
            AppIcons.theater,
            'Mode Spectacle · synchronisation automatique suspendue',
          )
        : null;
    if (reason == null) return const SizedBox.shrink();

    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          StrokeIcon(reason.$1, size: AppIconSize.sm, color: muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              reason.$2,
              style: TextStyle(fontSize: 11, color: muted),
            ),
          ),
        ],
      ),
    );
  }

  /// Actualisation manuelle des bibliothèques Drive : une action, pas un état.
  /// L'état de chaque bibliothèque (dernière synchro, indexation, conflit) vit
  /// sur sa propre ligne ; ce bouton ne fait que relancer la séquence complète
  /// (utile quand la veille, qui ne fait jamais de scan complet, y renonce).
  Widget _buildRefreshButton() {
    return BoxedIconButton(
      icon: AppIcons.refresh,
      tooltip: networkAllowed
          ? 'Actualiser depuis Drive'
          : 'Mode hors ligne — passez en mode Connecté pour actualiser',
      framed: false,
      compact: true,
      // Désactivé pendant la passe : pas de seconde passe en parallèle.
      onPressed: _canRefresh ? onRefresh : null,
    );
  }

  Widget _buildEmptyIndexedState(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          StrokeIcon(AppIcons.folderOff, size: 48, color: muted),
          const SizedBox(height: 8),
          Text(
            'Aucun dossier indexé',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: muted),
          ),
          const SizedBox(height: 8),
          Text(
            'Ajoutez un dossier local ou un dossier Drive',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: muted.withValues(alpha: 0.8)),
          ),
        ],
      ),
    );
  }

  /// Pied de carte résumant l'état de la base — remplace l'ancienne icône « i »
  /// peu découvrable : le décompte est désormais visible, et le tap ouvre le
  /// détail complet (taille, chemin copiable).
  Widget _buildDatabaseSummaryFooter(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final soundLabel = '$soundCount son${soundCount > 1 ? 's' : ''}';
    return Column(
      children: [
        const Divider(height: 24),
        InkWell(
          onTap: onShowDatabaseState,
          borderRadius: AppRadius.radiusLg,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            child: Row(
              children: [
                StrokeIcon(AppIcons.storage, size: 16, color: muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$soundLabel · $dbSizeLabel',
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                ),
                StrokeIcon(AppIcons.info, size: 16, color: muted),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
