import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';

class ChordProRenderer extends StatelessWidget {
  const ChordProRenderer({
    super.key,
    required this.content,
    required this.showChords,
  });

  final String content;
  final bool showChords;

  @override
  Widget build(BuildContext context) {
    final normalized = content.replaceAll('\r\n', '\n');
    final lines = normalized.split('\n');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          ChordProLine(line: line, showChords: showChords),
        const SizedBox(height: 40),
      ],
    );
  }
}

class ChordProLine extends StatelessWidget {
  const ChordProLine({super.key, required this.line, required this.showChords});

  final String line;
  final bool showChords;

  @override
  Widget build(BuildContext context) {
    if (line.trim().isEmpty) {
      return const SizedBox(height: 32);
    }

    final commentMatch = RegExp(
      r'^\s*\{(?:c|comment|oc|soc|eoc):\s*(.*?)\}\s*$',
      caseSensitive: false,
    ).firstMatch(line);

    if (commentMatch != null) {
      final label = (commentMatch.group(1) ?? '').trim();
      if (label.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.accentMain.withValues(alpha: 0.10),
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(10),
              bottomRight: Radius.circular(10),
            ),
            border: Border(
              left: BorderSide(color: AppColors.accentMain, width: 4),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: AppColors.accentMain.withValues(alpha: 0.85),
                fontWeight: FontWeight.w800,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ),
      );
    }

    final lyricStyle =
        Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: AppColors.textMain,
          fontSize: 18,
          height: showChords ? 3.1 : 1.45,
        ) ??
        TextStyle(
          color: AppColors.textMain,
          fontSize: 18,
          height: showChords ? 3.1 : 1.45,
        );

    final chordStyle =
        Theme.of(context).textTheme.bodySmall?.copyWith(
          color: AppColors.accentMain,
          fontWeight: FontWeight.w800,
          fontSize: 12,
          fontFamily: 'monospace',
          height: 1,
        ) ??
        const TextStyle(
          color: AppColors.accentMain,
          fontWeight: FontWeight.w800,
          fontSize: 12,
          fontFamily: 'monospace',
          height: 1,
        );

    final parsed = _parseChordLine(line);
    final direction = Directionality.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = _ChordProLinePainter(
          plainText: parsed.plainText,
          chords: parsed.chords,
          showChords: showChords,
          lyricStyle: lyricStyle,
          chordStyle: chordStyle,
          textDirection: direction,
        );

        return CustomPaint(
          size: Size(
            constraints.maxWidth,
            painter.computeHeight(constraints.maxWidth),
          ),
          painter: painter,
        );
      },
    );
  }
}

typedef _ChordMarker = ({int offset, String chord});

class _ParsedChordLine {
  const _ParsedChordLine({required this.plainText, required this.chords});

  final String plainText;
  final List<_ChordMarker> chords;
}

_ParsedChordLine _parseChordLine(String raw) {
  final chordRegex = RegExp(r'\[(.*?)\]');

  final chords = <_ChordMarker>[];
  final buffer = StringBuffer();
  var cursor = 0;
  var plainOffset = 0;

  for (final m in chordRegex.allMatches(raw)) {
    if (m.start > cursor) {
      final lyricPart = raw.substring(cursor, m.start);
      buffer.write(lyricPart);
      plainOffset += lyricPart.length;
    }

    final chord = (m.group(1) ?? '').trim();
    if (chord.isNotEmpty) {
      chords.add((offset: plainOffset, chord: chord));
    }

    cursor = m.end;
  }

  if (cursor < raw.length) {
    final tail = raw.substring(cursor);
    buffer.write(tail);
  }

  return _ParsedChordLine(plainText: buffer.toString(), chords: chords);
}

class _ChordProLinePainter extends CustomPainter {
  _ChordProLinePainter({
    required this.plainText,
    required this.chords,
    required this.showChords,
    required this.lyricStyle,
    required this.chordStyle,
    required this.textDirection,
  });

  final String plainText;
  final List<_ChordMarker> chords;
  final bool showChords;
  final TextStyle lyricStyle;
  final TextStyle chordStyle;
  final TextDirection textDirection;

  late final String _chordsSignature = chords
      .map((m) => '${m.offset}:${m.chord}')
      .join('|');

  double computeHeight(double maxWidth) {
    final tp = TextPainter(
      text: TextSpan(text: plainText, style: lyricStyle),
      textDirection: textDirection,
    )..layout(maxWidth: maxWidth);

    return tp.height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final lyricPainter = TextPainter(
      text: TextSpan(text: plainText, style: lyricStyle),
      textDirection: textDirection,
    )..layout(maxWidth: size.width);

    lyricPainter.paint(canvas, Offset.zero);

    if (!showChords || chords.isEmpty) return;

    for (final marker in chords) {
      final chordPainter = TextPainter(
        text: TextSpan(text: marker.chord, style: chordStyle),
        textDirection: textDirection,
      )..layout();

      final safeOffset = marker.offset.clamp(0, plainText.length);
      final selection = TextSelection(
        baseOffset: safeOffset,
        extentOffset: (safeOffset + 1).clamp(0, plainText.length),
      );
      final boxes = lyricPainter.getBoxesForSelection(selection);

      final dx = boxes.isNotEmpty
          ? boxes.first.left
          : lyricPainter
                .getOffsetForCaret(TextPosition(offset: safeOffset), Rect.zero)
                .dx;
      final dy = boxes.isNotEmpty
          ? boxes.first.top
          : lyricPainter
                .getOffsetForCaret(TextPosition(offset: safeOffset), Rect.zero)
                .dy;

      // Place chord above the lyric glyph box.
      final chordY = (dy - chordPainter.height - 2).clamp(0.0, size.height);

      chordPainter.paint(canvas, Offset(dx, chordY));
    }
  }

  @override
  bool shouldRepaint(covariant _ChordProLinePainter oldDelegate) {
    return oldDelegate.plainText != plainText ||
        oldDelegate.showChords != showChords ||
        oldDelegate.lyricStyle != lyricStyle ||
        oldDelegate.chordStyle != chordStyle ||
        oldDelegate._chordsSignature != _chordsSignature;
  }
}
