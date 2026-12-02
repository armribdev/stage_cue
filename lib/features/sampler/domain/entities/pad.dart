import 'free_grid.dart';
import 'sound.dart';

enum PadPlayMode { random, sequential }

class Pad {
  final int id;
  final int boardId;
  final String? name;
  final int? colorValue;
  final int sortOrder;
  final int rowIndex;
  final PadPlayMode playMode;
  final DateTime createdAt;
  final List<Sound> sounds;

  /// Touche qui déclenche le pad (`LogicalKeyboardKey.keyId`), sa place dans la
  /// vue clavier de la scène ; `null` = aucune (décision 0054).
  final int? hotkey;

  /// Cellule du pad dans la vue « Libre » (décision 0055) ; `null` = pas posé.
  /// Les deux vont ensemble : voir [freeCell].
  final int? freeCol;
  final int? freeRow;

  const Pad({
    required this.id,
    required this.boardId,
    this.name,
    this.colorValue,
    required this.sortOrder,
    this.rowIndex = 0,
    this.playMode = PadPlayMode.random,
    required this.createdAt,
    this.sounds = const [],
    this.hotkey,
    this.freeCol,
    this.freeRow,
  });

  /// Cellule posée dans la vue « Libre », `null` si le pad n'y est pas posé.
  FreeCell? get freeCell {
    final col = freeCol;
    final row = freeRow;
    return col == null || row == null ? null : (col: col, row: row);
  }

  /// Numéros 1-based des multipads dans l'ordre d'affichage du plateau.
  static Map<int, int> multipadNumbersFor(Iterable<Pad> padsInBoardOrder) {
    var index = 0;
    final numbers = <int, int>{};
    for (final pad in padsInBoardOrder) {
      if (pad.sounds.length > 1) {
        index++;
        numbers[pad.id] = index;
      }
    }
    return numbers;
  }

  String get displayName => resolveDisplayName();

  String resolveDisplayName({int? multipadNumber}) {
    if (name != null && name!.isNotEmpty) return name!;
    if (sounds.length > 1) {
      final number = multipadNumber;
      return number != null ? 'Multipad #$number' : 'Multipad';
    }
    if (sounds.isNotEmpty) {
      return sounds.first.displayName;
    }
    return 'Pad';
  }

  /// Vrai si le pad ne contient que des sons de type musique.
  bool get isMusicPad =>
      sounds.isNotEmpty &&
      sounds.every((sound) => sound.type == SoundType.music);

  /// Vrai si le pad ne contient que des sons de type ambiance : il passe par
  /// la voie ambiance de la régie (une seule à la fois, en boucle).
  bool get isAmbiancePad =>
      sounds.isNotEmpty &&
      sounds.every((sound) => sound.type == SoundType.ambiance);

  /// Pad joué sur une voie exclusive mono-voix (musique ou ambiance) plutôt
  /// qu'en polyphonie comme un bruitage.
  bool get isExclusiveVoicePad => isMusicPad || isAmbiancePad;

  Pad copyWith({
    String? name,
    bool clearName = false,
    int? colorValue,
    bool clearColor = false,
    int? hotkey,
    bool clearHotkey = false,
    FreeCell? freeCell,
    bool clearFreeCell = false,
    int? sortOrder,
    int? rowIndex,
    PadPlayMode? playMode,
    List<Sound>? sounds,
  }) {
    return Pad(
      id: id,
      boardId: boardId,
      name: clearName ? null : (name ?? this.name),
      colorValue: clearColor ? null : (colorValue ?? this.colorValue),
      sortOrder: sortOrder ?? this.sortOrder,
      rowIndex: rowIndex ?? this.rowIndex,
      playMode: playMode ?? this.playMode,
      createdAt: createdAt,
      sounds: sounds ?? this.sounds,
      hotkey: clearHotkey ? null : (hotkey ?? this.hotkey),
      freeCol: clearFreeCell ? null : (freeCell?.col ?? freeCol),
      freeRow: clearFreeCell ? null : (freeCell?.row ?? freeRow),
    );
  }
}
