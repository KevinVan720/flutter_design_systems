part of '../stint_nothing.dart';

/// Each agent's glyph, seven dots by seven, and what it plays while the agent
/// works: Quill writes a line, Tally counts to five, Pin puts a pin in.
const _glyphs = <String, List<List<String>>>{
  'quill': [
    [
      '.....#.',
      '....###',
      '...###.',
      '..###..',
      '.###...',
      '.##....',
      '#......',
    ],
    [
      '...##..',
      '..###..',
      '.###...',
      '.##....',
      '#......',
      '.......',
      '#......',
    ],
    [
      '....##.',
      '...###.',
      '..###..',
      '..##...',
      '.#.....',
      '.......',
      '##.....',
    ],
    [
      '.....##',
      '....###',
      '...###.',
      '...##..',
      '..#....',
      '.......',
      '####...',
    ],
    [
      '......#',
      '.....##',
      '....###',
      '....##.',
      '...#...',
      '.......',
      '#####..',
    ],
  ],
  'tally': [
    [
      '.......',
      '#.#.#.#',
      '#.#.###',
      '#.###.#',
      '###.#.#',
      '#.#.#.#',
      '.......',
    ],
    [
      '.......',
      '#......',
      '#......',
      '#......',
      '#......',
      '#......',
      '.......',
    ],
    [
      '.......',
      '#.#....',
      '#.#....',
      '#.#....',
      '#.#....',
      '#.#....',
      '.......',
    ],
    [
      '.......',
      '#.#.#..',
      '#.#.#..',
      '#.#.#..',
      '#.#.#..',
      '#.#.#..',
      '.......',
    ],
    [
      '.......',
      '#.#.#.#',
      '#.#.#.#',
      '#.#.#.#',
      '#.#.#.#',
      '#.#.#.#',
      '.......',
    ],
  ],
  'pin': [
    [
      '.#####.',
      '..###..',
      '..###..',
      '.#####.',
      '...#...',
      '...#...',
      '...#...',
    ],
    [
      '..###..',
      '..###..',
      '.#####.',
      '...#...',
      '...#...',
      '.......',
      '##...##',
    ],
    [
      '.......',
      '..###..',
      '..###..',
      '.#####.',
      '...#...',
      '...#...',
      '##.#.##',
    ],
    [
      '.......',
      '.......',
      '..###..',
      '..###..',
      '.#####.',
      '...#...',
      '#.###.#',
    ],
  ],
};

/// What every glyph at work plays to, so that they blink together. It beats
/// only while one is in sight.
class _GlyphBeat extends ChangeNotifier implements ValueListenable<int> {
  static const _time = Duration(milliseconds: 360);

  @override
  int value = 0;
  Timer? _timer;

  @override
  void addListener(VoidCallback listener) {
    super.addListener(listener);
    _timer ??= Timer.periodic(_time, (_) {
      value++;
      notifyListeners();
    });
  }

  @override
  void removeListener(VoidCallback listener) {
    super.removeListener(listener);
    if (hasListeners) return;
    _timer?.cancel();
    _timer = null;
  }
}

final _beat = _GlyphBeat();

/// An agent's glyph on its dark disc. It plays while the agent [works].
class _Glyph extends StatelessWidget {
  const _Glyph(this.agent, {required this.size, required this.works});

  final String agent;
  final double size;
  final bool works;

  @override
  Widget build(BuildContext context) {
    final plays =
        works &&
        !rawReduceMotionOf(context) &&
        TickerMode.valuesOf(context).enabled;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: _GlyphPainter(
          _glyphs[agent]!,
          radius: math.min(size / 2, context.look.corners.control),
          beat: plays ? _beat : null,
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.frames, {required this.radius, required this.beat})
    : super(repaint: beat);

  final List<List<String>> frames;
  final double radius;
  final _GlyphBeat? beat;

  static const _ground = Color(0xFF111111),
      _lit = Color(0xFFFFFFFF),
      _dark = Color(0x26FFFFFF);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      Paint()..color = _ground,
    );
    final picture = frames[(beat?.value ?? 0) % frames.length];
    final step = side * .1, start = side / 2 - 3 * step;
    final lit = Paint()..color = _lit, dark = Paint()..color = _dark;
    for (final (y, row) in picture.indexed) {
      for (var x = 0; x < row.length; x++) {
        final on = row[x] == '#';
        // The dots that are off are there to see where there is room for them.
        if (!on && side < 44) continue;
        canvas.drawCircle(
          Offset(start + x * step, start + y * step),
          step * .42,
          on ? lit : dark,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.frames != frames || old.radius != radius || old.beat != beat;
}
