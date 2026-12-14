import '../../../../core/database/database.dart' as db;
import '../datasources/local_autotag_datasource.dart';

/// Façade des écritures de maintenance sur l'analyse de tags (décision 0049) :
/// la présentation passe par elle plutôt que par la datasource.
class AutoTagMaintenanceRepository {
  final LocalAutoTagDataSource _data;

  AutoTagMaintenanceRepository(db.AppDatabase database)
    : _data = LocalAutoTagDataSource(database);

  /// Rouvre l'analyse des sons [soundIds] ; renvoie le nombre rouvert.
  Future<int> reopenAnalysis(
    Iterable<int> soundIds, {
    required bool dropEmbeddings,
  }) => _data.reopenAnalysis(soundIds, dropEmbeddings: dropEmbeddings);
}
