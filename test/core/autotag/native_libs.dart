import 'dart:io';

/// Chemin de la bibliothèque ONNX Runtime construite avec l'application, ou
/// `null` : `flutter test` ne la construit pas, il faut un `flutter build windows`
/// (ou `linux`). Sans elle, les tests qui en dépendent sont sautés, comme en CI.
/// Celle de flutter_soloud, elle, est construite par son hook avant les tests.
String? onnxRuntimeLibraryPath() {
  final names = Platform.isWindows
      ? ['onnxruntime.dll']
      : ['libonnxruntime.so'];
  final dirs = Platform.isWindows
      ? [
          for (final m in ['Debug', 'Release', 'Profile'])
            'build/windows/x64/runner/$m',
        ]
      : [
          for (final m in ['debug', 'release', 'profile'])
            'build/linux/x64/$m/bundle/lib',
        ];
  for (final d in dirs) {
    for (final n in names) {
      final f = File('$d/$n');
      if (f.existsSync()) return f.absolute.path;
    }
  }
  return null;
}
