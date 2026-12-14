# add-migration

Checklist pour ajouter une migration de schéma Drift sans casser les bases existantes.

## Étapes

**1. Modifier le schéma** dans `lib/core/database/database.dart` ou `lib/core/database/sounds.dart`

**2. Incrémenter la version** dans `AppDatabase` :
```dart
@override
int get schemaVersion => N; // était N-1
```

**3. Ajouter le cas de migration** dans `_upgrade` (`lib/core/database/database_migrations.dart`, N ≥ 57 ; la v56 est la base, décision 0056) :
```dart
Future<void> _upgrade(Migrator m, int from, int to) async {
  if (from < N) {
    await m.addColumn(sounds, sounds.newColumn);
    // ou : await m.createTable(newTable);
  }
}
```

**4. Régénérer le code** :
```sh
flutter pub run build_runner build --delete-conflicting-outputs
```

**5. Vérifier** :
```sh
dart analyze
flutter test
```

## Checklist avant commit

- [ ] `schemaVersion` incrémentée
- [ ] Étape `_upgrade` ajoutée pour la nouvelle version, avec son test de palier dans `test/core/database/schema_test.dart`
- [ ] `onCreate` toujours cohérent avec le schéma final
- [ ] build_runner relancé, `*.g.dart` à jour
- [ ] `dart analyze` sans erreurs
- [ ] Tests passent

## Pattern pour nouvelles tables

```dart
if (from < N) {
  await m.createTable(newTable);
}
```

Les nouvelles tables doivent aussi être dans le callback `onCreate` pour les installations fraîches.
