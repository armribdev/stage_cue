// Schéma d'une base neuve et alignement du catalogue de tags à l'ouverture.
//
// Depuis la décision 0056, `onCreate` est le seul chemin de création : il n'y a
// plus d'étapes de migration avant v56. Dès la première sortie, chaque
// changement de schéma ajoute son test de palier ici (voir `database_migrations.dart`).

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stage_cue/core/database/database.dart' as db;

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('stagecue_migration_test');
    file = File('${dir.path}/test.sqlite');
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  test('chaque ouverture aligne les tags sur le catalogue, sans migration : '
      'tag retiré supprimé avec ses usages, tag fusionné remplacé', () async {
    var database = db.AppDatabase.forTesting(NativeDatabase(file));
    Future<int> count(String sql) async =>
        (await database.customSelect(sql).getSingle()).read<int>('c');
    // Une base déjà au schéma courant, dont les tags dépassent le catalogue :
    // une migration de données ne repasse pas, seul `beforeOpen` les rattrape.
    for (final (category, tag) in [
      ('ACTION', 'Verser'), // élagué
      ('ACTION', 'Rire'), // fusionné dans Voix
      ('AMBIANCE', 'Forêt'), // fusionné dans Nature
      ('AMBIANCE', 'Orage'), // fusionné dans Météo
      ('AMBIANCE', 'Pluie'), // fusionné dans Météo
      ('AMBIANCE', 'Mer'), // fusionné dans Nature
      ('AMBIANCE', 'Silence'), // élagué
    ]) {
      await database.customStatement(
        'INSERT INTO tags (category_id, name, normalized_name) VALUES '
        '((SELECT id FROM tag_categories WHERE name = ?), ?, ?)',
        [category, tag, tag.toLowerCase().replaceAll('ê', 'e')],
      );
    }
    await database.customStatement(
      "INSERT INTO sounds (title, file_path, display_name) "
      "VALUES ('s', '/s.wav', 's')",
    );
    await database.customStatement(
      'INSERT INTO sound_tags (sound_id, tag_id) '
      "SELECT (SELECT id FROM sounds LIMIT 1), id FROM tags WHERE name IN "
      "('Verser', 'Rire', 'Orage', 'Pluie')",
    );
    await database.customStatement(
      'INSERT INTO sound_auto_tags (sound_id, tag_id, score, updated_at) '
      "SELECT (SELECT id FROM sounds LIMIT 1), id, 0.5, 0 FROM tags "
      "WHERE name IN ('Verser', 'Forêt')",
    );
    // Un tag du catalogue qui manque (ajouté depuis par une version de l'app).
    await database.customStatement(
      "DELETE FROM tag_aliases WHERE tag_id IN "
      "(SELECT id FROM tags WHERE name = 'Voix')",
    );
    await database.customStatement("DELETE FROM tags WHERE name = 'Voix'");
    await database.close();

    database = db.AppDatabase.forTesting(NativeDatabase(file));
    Future<int> tags(String name) =>
        count("SELECT COUNT(*) AS c FROM tags WHERE name = '$name'");

    expect(await tags('Verser'), 0);
    expect(await tags('Rire'), 0);
    expect(await tags('Forêt'), 0);
    expect(await tags('Orage'), 0);
    expect(await tags('Pluie'), 0);
    expect(await tags('Mer'), 0);
    expect(await tags('Silence'), 0);
    expect(await tags('Voix'), 1, reason: 'tag du catalogue recréé');
    expect(
      await count(
        'SELECT COUNT(*) AS c FROM sound_tags st JOIN tags t '
        "ON t.id = st.tag_id WHERE t.name = 'Voix'",
      ),
      1,
      reason: 'l’usage du tag fusionné est passé à la famille',
    );
    expect(
      await count(
        'SELECT COUNT(*) AS c FROM sound_tags st JOIN tags t '
        "ON t.id = st.tag_id WHERE t.name = 'Météo'",
      ),
      1,
      reason: 'Orage et Pluie ne font plus qu’un usage, sur Météo',
    );
    expect(await count('SELECT COUNT(*) AS c FROM sound_tags'), 2);
    expect(
      await count(
        'SELECT COUNT(*) AS c FROM sound_auto_tags a JOIN tags t '
        "ON t.id = a.tag_id WHERE t.name = 'Nature'",
      ),
      1,
      reason: 'la suggestion suit le tag fusionné',
    );
    expect(await count('SELECT COUNT(*) AS c FROM sound_auto_tags'), 1);
    await database.close();
  });

  test('une installation neuve n’a pas de catégorie MUSIQUE', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase(file));
    final rows = await database
        .customSelect('SELECT name FROM tag_categories ORDER BY sort_order')
        .get();
    expect(rows.map((r) => r.read<String>('name')), [
      'ACTION',
      'OBJET',
      'MATIERE',
      'AMBIANCE',
      'EMOTION_STYLE',
    ]);
    await database.close();
  });

  test('une base neuve porte l’index d’identité des sons', () async {
    final database = db.AppDatabase.forTesting(NativeDatabase(file));
    final rows = await database
        .customSelect(
          "SELECT name FROM sqlite_master "
          "WHERE type = 'index' AND name = 'idx_sounds_drive_file_id'",
        )
        .get();
    expect(rows, hasLength(1));
    await database.close();
  });

  test(
    'une base antérieure à la v56 est refusée, pas migrée à moitié',
    () async {
      var database = db.AppDatabase.forTesting(NativeDatabase(file));
      await database.customStatement('SELECT 1');
      await database.customStatement('PRAGMA user_version = 55');
      await database.close();

      database = db.AppDatabase.forTesting(NativeDatabase(file));
      await expectLater(
        database.customStatement('SELECT 1'),
        throwsA(isA<StateError>()),
      );
      await database.close();
    },
  );
}
