part of 'database.dart';

/// Première version du schéma qui existe hors de la machine de développement :
/// `onCreate` crée directement ce schéma, aucune étape ne remonte de plus bas
/// (décision 0056). Une base plus ancienne est refusée, pas migrée à moitié.
const int kBaselineSchemaVersion = 56;

/// Migrations du schéma : le corps de `onUpgrade` (une étape `if (from < N)` par
/// version, à partir de la 57) et les aides qu'elles seules utilisent. La
/// stratégie (`schemaVersion`, `onCreate`, `beforeOpen`) reste dans
/// [AppDatabase].
///
/// Dès la première sortie, tout changement de schéma ajoute ici son étape **et**
/// son test de palier dans `test/core/database/schema_test.dart`.
extension _AppDatabaseMigrations on AppDatabase {
  Future<void> _upgrade(Migrator m, int from, int to) async {
    if (from < kBaselineSchemaVersion) {
      throw StateError(
        'Base en v$from : plus ancienne que la v$kBaselineSchemaVersion, '
        'première version migrable (décision 0056). Supprimer la base.',
      );
    }
  }
}
