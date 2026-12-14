import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Tests d'architecture : font respecter les règles de `CLAUDE.md` et de
/// `.claude/rules/` qui n'étaient jusqu'ici qu'écrites.
///
/// Chaque règle balaie le code de `lib/` (commentaires et chaînes exclus de la
/// recherche) et liste ses exceptions **explicitement** : ajouter un fichier
/// à une liste d'exceptions est une décision à justifier, pas un raccourci.
void main() {
  final dartFiles = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.endsWith('.g.dart'))
      .toList();

  String norm(String path) => path.replaceAll(r'\', '/');

  /// Code sans commentaires de ligne ni de bloc, pour ne pas matcher la
  /// documentation qui cite justement l'API interdite.
  String stripComments(String source) => source
      .split(RegExp(r'\r?\n'))
      .map((line) => line.replaceFirst(RegExp(r'//.*$'), ''))
      .join('\n')
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '');

  /// Lignes `fichier:n` de `lib/` où [pattern] apparaît, hors [allowed].
  List<String> violations(
    RegExp pattern, {
    Set<String> allowed = const {},
    bool Function(String path)? onlyIf,
  }) {
    final found = <String>[];
    for (final file in dartFiles) {
      final path = norm(file.path);
      if (allowed.contains(path)) continue;
      if (onlyIf != null && !onlyIf(path)) continue;
      final lines = stripComments(file.readAsStringSync()).split('\n');
      for (var i = 0; i < lines.length; i++) {
        if (pattern.hasMatch(lines[i])) found.add('$path:${i + 1}');
      }
    }
    return found;
  }

  void expectNone(List<String> found, String rule) {
    expect(found, isEmpty, reason: '$rule\n${found.join('\n')}');
  }

  test('aucune icône Material `Icons.*` : tout passe par AppIcons', () {
    expectNone(
      violations(RegExp(r'(?<![A-Za-z0-9_])Icons\.')),
      'Utiliser AppIcons + StrokeIcon (ui.md, décisions 0034 / 0038).',
    );
  });

  test('aucun showDialog ni ScaffoldMessenger direct', () {
    expectNone(
      violations(
        RegExp(r'\bshowDialog\b|\bshowSnackBar\b|\bScaffoldMessenger\b'),
        allowed: const {
          // Implémentations des wrappers eux-mêmes.
          'lib/core/theme/app_dialog.dart',
          'lib/core/utils/app_snackbar.dart',
          'lib/core/utils/app_toast_host.dart',
        },
      ),
      'Utiliser showAppDialog / AppSnackBar.show (ui.md, décision 0033).',
    );
  });

  test('aucun debugPrint / print brut hors des journaux', () {
    expectNone(
      violations(
        RegExp(r'\bdebugPrint\s*\(|(?<![A-Za-z0-9_.])print\s*\('),
        allowed: const {
          // Sorties console des canaux de journalisation (logging.md).
          'lib/core/audio/audio_load_log.dart',
          'lib/core/sync/sync_log.dart',
          'lib/core/logging/log_sink.dart',
        },
      ),
      'Journaliser via SyncLog / AudioLoadLog / UpdateLog / AppLog '
      '(logging.md, décision 0025).',
    );
  });

  test('le domaine reste du Dart pur (aucun import Flutter)', () {
    expectNone(
      violations(
        RegExp(
          r'''import\s+['"](package:flutter/|package:flutter_[a-z_]+/|dart:ui)''',
        ),
        onlyIf: (path) => path.contains('/domain/'),
      ),
      'domain/ : Dart pur, zéro Flutter (CLAUDE.md).',
    );
  });

  test('presentation/ n\'importe aucune datasource (ratchet)', () {
    // Dette connue : ces fichiers construisent ou typent une datasource sans
    // passer par un repository. La liste ne doit que rétrécir ; une nouvelle
    // entrée est une décision à justifier. Les imports de repositories
    // (`data/repositories/`) ne sont pas visés : ~30 fichiers en dépendent.
    expectNone(
      violations(
        RegExp(r'''import\s+['"][^'"]*data/datasources/'''),
        onlyIf: (path) => path.contains('/presentation/'),
        allowed: const {
          'lib/features/sampler/presentation/providers/maintenance_recompute_controller.dart',
          'lib/features/sampler/presentation/providers/tag_catalog_editor_controller.dart',
          'lib/features/sampler/presentation/screens/settings_screen.dart',
          'lib/features/sampler/presentation/screens/tag_catalog_editor_screen.dart',
          'lib/features/sampler/presentation/widgets/tag_catalog_edit_dialog.dart',
        },
      ),
      'presentation/ ne doit pas importer data/datasources/ : passer par un '
      'repository (CLAUDE.md, architecture Clean).',
    );
  });
}
