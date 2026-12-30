import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FragmentShader;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'material/program.dart';
import 'theme/theme.dart';

// Not exported.

/// Draws the material's program once in a frame of its own, before the first
/// picture of [child]: a browser builds it then, which takes a phone as long as
/// all the rest of a page. [child] is laid out meanwhile and shows in the next
/// frame.
class PolariscopeOpening extends StatefulWidget {
  /// Does so if it is [enabled], once for the app's run.
  const PolariscopeOpening({
    super.key,
    required this.enabled,
    required this.child,
  });

  /// Whether it does.
  final bool enabled;

  /// The app.
  final Widget child;

  @override
  State<PolariscopeOpening> createState() => _PolariscopeOpeningState();
}

class _PolariscopeOpeningState extends State<PolariscopeOpening> {
  // The program lasts as long as the page.
  static bool _isBuilt = false;

  late bool _shows = !widget.enabled || _isBuilt;
  FragmentShader? _shader;

  @override
  void initState() {
    super.initState();
    if (!_shows) unawaited(_open());
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    await PolariscopeMaterial.load().timeout(
      const Duration(seconds: 3),
      onTimeout: () => false,
    );
    if (!mounted) return;
    setState(() => _shader = PolariscopeMaterial.shaderAtRest());
    // It stays for three frames on the screen: the web leaves one out when it is
    // late, as the very first may be.
    final binding = WidgetsBinding.instance;
    for (
      var shown = 0;
      shown < 3;
      shown += binding.sendFramesToEngine ? 1 : 0
    ) {
      binding.scheduleFrame();
      await binding.endOfFrame;
      if (!mounted) return;
    }
    setState(() {
      _shows = _isBuilt = true;
      _shader?.dispose();
      _shader = null;
    });
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: switch (_shader) {
      null => null,
      final shader => _AtRest(shader),
    },
    child: Visibility.maintain(visible: _shows, child: widget.child),
  );
}

class _AtRest extends CustomPainter {
  const _AtRest(this.shader);

  final FragmentShader shader;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(
    const Rect.fromLTWH(0, 0, 8, 8),
    PolariscopePaint.forShader(shader),
  );

  @override
  bool shouldRepaint(_AtRest old) => old.shader != shader;
}

/// Draws what the parts draw beside the material once, too faint to be seen,
/// after the first picture stands: on the web a first touch doesn't wait for it
/// then, and neither does the first picture.
class PolariscopeFirstUse extends StatelessWidget {
  /// Draws it over [child].
  const PolariscopeFirstUse({super.key, required this.child});

  /// The app.
  final Widget child;

  /// Whether it does, as [RawDrawAhead.enabled].
  static bool isOn = kIsWeb && !kDebugMode;

  @override
  Widget build(BuildContext context) => RawDrawAhead(
    enabled: isOn,
    pieces: [(_) => const _Fading()],
    windowPieces: [
      for (final draw in _plain) (_) => _Plain(draw),
      if (defaultTargetPlatform
          case TargetPlatform.iOS || TargetPlatform.android)
        (_) => const _Lens(),
    ],
    child: child,
  );

  // The renderer builds a program for each kind of drawing the first time it
  // meets one. A frame each, so that none has many.
  static const List<void Function(Canvas canvas, Color color, double ratio)>
  _plain = [_clipped, _dots, _ovals, _icons, _letters, _manyIcons];

  // A fill under a clip with four round corners (a carousel's window, a printed
  // face), on whole pixels and off them.
  static void _clipped(Canvas canvas, Color color, double ratio) => canvas
    ..clipRRect(_round)
    ..drawRect(_box, Paint()..color = color)
    ..drawRect(_box.deflate(0.5), Paint()..color = color);

  // Dots and rings (pins, a barrier behind them). A box between them: a dot and
  // a ring drawn one after the other are drawn as one, which is a third kind.
  static void _dots(Canvas canvas, Color color, double ratio) => canvas
    ..drawCircle(const Offset(4.3, 4.3), 3, Paint()..color = color)
    ..drawRect(_box, Paint()..color = color)
    ..drawCircle(const Offset(4.3, 4.3), 3, _line(color));

  // The same while they move, longer than wide.
  static void _ovals(Canvas canvas, Color color, double ratio) => canvas
    ..drawOval(const Rect.fromLTWH(0.5, 1.5, 7, 4), Paint()..color = color)
    ..drawRect(_box, Paint()..color = color)
    ..drawOval(const Rect.fromLTWH(0.5, 1.5, 7, 4), _line(color));

  // An icon and the halo round it.
  static void _icons(Canvas canvas, Color color, double ratio) {
    final icon = Path()
      ..moveTo(2, 8)
      ..lineTo(6, 12)
      ..cubicTo(8, 4, 12, 4, 14, 2)
      ..addOval(const Rect.fromLTWH(3, 3, 7, 7));
    canvas
      ..drawPath(icon, Paint()..color = color)
      ..drawPath(
        icon,
        _line(color)
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  // Words with their halo, and words under a round clip (a printed chip's).
  static void _letters(Canvas canvas, Color color, double ratio) {
    void write(Paint foreground) {
      final words = TextPainter(
        text: TextSpan(
          text: 'Aa',
          style: TextStyle(fontSize: 12, foreground: foreground),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      words
        ..paint(canvas, Offset.zero)
        ..dispose();
    }

    write(_line(color)..strokeJoin = StrokeJoin.round);
    canvas.clipRRect(_round);
    write(Paint()..color = color);
  }

  // A page full of icons. The renderer fills a frame's small paths with one
  // pair of programs, and with another once they have more than about fifty
  // pieces over more than 256 by 256 pixels. Each path is another, since it
  // keeps one it has drawn.
  static void _manyIcons(Canvas canvas, Color color, double ratio) {
    final side = 200 / ratio;
    for (var k = 0; k < 3; k++) {
      final path = Path()..fillType = PathFillType.evenOdd;
      const n = 24;
      for (var i = 0; i <= n; i++) {
        final a = 2 * math.pi * i / n + k;
        final r = side / 2 * (i.isEven ? 1 : 0.7);
        final p = Offset(
          side / 2 + r * math.cos(a),
          side / 2 + r * math.sin(a),
        );
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.quadraticBezierTo(side / 2, side / 2, p.dx, p.dy);
        }
      }
      canvas.drawPath(path..close(), Paint()..color = color);
    }
  }

  static const Rect _box = Rect.fromLTWH(0, 0, 8, 8);
  static final RRect _round = RRect.fromRectAndRadius(
    _box,
    const Radius.circular(3),
  );

  static Paint _line(Color color) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;
}

class _Plain extends StatelessWidget {
  const _Plain(this.draw);

  final void Function(Canvas canvas, Color color, double ratio) draw;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _PlainPainter(
      draw,
      PolariscopeTheme.of(context).colors.stage.withAlpha(1),
      MediaQuery.devicePixelRatioOf(context),
    ),
  );
}

class _PlainPainter extends CustomPainter {
  const _PlainPainter(this.draw, this.color, this.ratio);

  final void Function(Canvas canvas, Color color, double ratio) draw;
  final Color color;
  final double ratio;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    draw(canvas, color, ratio);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlainPainter old) =>
      old.draw != draw || old.color != color || old.ratio != ratio;
}

// What fades as one, in a layer of its own: a toast that goes, a hint that comes.
// One drawing alone would need none.
class _Fading extends StatelessWidget {
  const _Fading();

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    return Align(
      alignment: Alignment.topLeft,
      child: ColoredBox(
        color: theme.colors.stage,
        child: Text('Aa', style: theme.textTheme.body),
      ),
    );
  }
}

// The lens a text field shows over a finger on a phone (RawTextMagnifier): what
// lies behind it made larger, its clip, its rim and its shadow.
class _Lens extends StatelessWidget {
  const _Lens();

  @override
  Widget build(BuildContext context) {
    final apple = defaultTargetPlatform == TargetPlatform.iOS;
    return Align(
      alignment: Alignment.topLeft,
      child: RawMagnifier(
        size: apple ? const Size(80, 47.5) : const Size(77.37, 37.9),
        magnificationScale: apple ? 1 : 1.25,
        focalPointOffset: const Offset(2.5, 2.25),
        clipBehavior: Clip.hardEdge,
        decoration: MagnifierDecoration(
          opacity: 1 / 255,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(
              apple
                  ? const Radius.elliptical(60, 50)
                  : const Radius.circular(40),
            ),
          ),
          shadows: [
            if (apple)
              const BoxShadow(
                color: Color.fromARGB(25, 0, 0, 0),
                blurRadius: 11,
                spreadRadius: 0.2,
                blurStyle: BlurStyle.outer,
              )
            else
              const BoxShadow(
                blurRadius: 1.5,
                offset: Offset(0, 2),
                spreadRadius: 0.75,
                color: Color.fromARGB(25, 0, 0, 0),
              ),
          ],
        ),
      ),
    );
  }
}
