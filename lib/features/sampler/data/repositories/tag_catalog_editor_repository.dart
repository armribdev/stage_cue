import '../../../../core/database/database.dart' as db;
import '../../domain/entities/tag_catalog_change.dart';
import '../datasources/local_tag_editing_datasource.dart';

/// Façade de l'éditeur de catalogue de tags de développement (décision 0047) :
/// la présentation passe par elle plutôt que par la datasource.
class TagCatalogEditorRepository {
  final LocalTagEditingDataSource _editor;

  TagCatalogEditorRepository(db.AppDatabase database)
    : _editor = LocalTagEditingDataSource(database);

  Future<List<TagEditorCategory>> load() => _editor.load();

  Future<TagCatalogChange> createTag({
    required int categoryId,
    required String name,
    List<String> aliases = const [],
  }) => _editor.createTag(categoryId: categoryId, name: name, aliases: aliases);

  Future<TagCatalogChange> renameTag({
    required int tagId,
    required String name,
  }) => _editor.renameTag(tagId: tagId, name: name);

  Future<TagCatalogChange> mergeTag({
    required int fromId,
    required int intoId,
  }) => _editor.mergeTag(fromId: fromId, intoId: intoId);

  Future<TagCatalogChange> deleteTag(int tagId) => _editor.deleteTag(tagId);

  Future<TagCatalogChange> addAlias({
    required int tagId,
    required String alias,
  }) => _editor.addAlias(tagId: tagId, alias: alias);

  Future<TagCatalogChange> removeAlias(int aliasId) =>
      _editor.removeAlias(aliasId);
}
