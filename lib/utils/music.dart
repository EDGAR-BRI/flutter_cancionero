class Music {
  static const List<String> notes = <String>[
    'C',
    'C#',
    'D',
    'D#',
    'E',
    'F',
    'F#',
    'G',
    'G#',
    'A',
    'A#',
    'B',
  ];

  static String normalizeNote(String note) {
    const map = <String, String>{
      'Db': 'C#',
      'Eb': 'D#',
      'Gb': 'F#',
      'Ab': 'G#',
      'Bb': 'A#',
      'Cb': 'B',
      'Fb': 'E',
      'E#': 'F',
      'B#': 'C',
    };
    return map[note] ?? note;
  }

  static int getSemidistance(String note1, String note2) {
    final n1 = normalizeNote(note1);
    final n2 = normalizeNote(note2);
    final i1 = notes.indexOf(n1);
    final i2 = notes.indexOf(n2);
    if (i1 == -1 || i2 == -1) return 0;
    return i2 - i1;
  }

  static String transposeChord(String chord, int semitones) {
    if (chord.isEmpty) return chord;

    final m = RegExp(r'^([A-G][#b]?)(.*)$').firstMatch(chord);
    if (m == null) return chord;

    var root = m.group(1) ?? '';
    var suffix = m.group(2) ?? '';
    root = normalizeNote(root);

    final rootIndex = notes.indexOf(root);
    if (rootIndex == -1) return chord;

    var newIndex = (rootIndex + semitones) % 12;
    if (newIndex < 0) newIndex += 12;
    final newRoot = notes[newIndex];

    if (suffix.contains('/')) {
      final lastSlash = suffix.lastIndexOf('/');
      final bass = suffix.substring(lastSlash + 1);
      final bassMatch = RegExp(r'^([A-G][#b]?)$').firstMatch(bass);
      if (bassMatch != null) {
        final bassRoot = normalizeNote(bassMatch.group(1)!);
        final bassIndex = notes.indexOf(bassRoot);
        if (bassIndex != -1) {
          var newBassIndex = (bassIndex + semitones) % 12;
          if (newBassIndex < 0) newBassIndex += 12;
          final newBass = notes[newBassIndex];
          suffix = '${suffix.substring(0, lastSlash)}/$newBass';
        }
      }
    }

    return '$newRoot$suffix';
  }

  static String transposeText(String text, String fromKey, String toKey) {
    final semitones = getSemidistance(fromKey, toKey);
    if (semitones == 0) return text;

    return text.replaceAllMapped(RegExp(r'\[(.*?)\]'), (match) {
      final chord = match.group(1) ?? '';
      return '[${transposeChord(chord, semitones)}]';
    });
  }

  static String getTransposedKey(String key, int semitones) {
    final n = normalizeNote(key);
    final idx = notes.indexOf(n);
    if (idx == -1) return key;

    var newIdx = (idx + semitones) % 12;
    if (newIdx < 0) newIdx += 12;
    return notes[newIdx];
  }
}
