import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'parts/common.dart';
import 'parts/navigation.dart';
import 'parts/opening.dart';
import 'parts/select.dart';
import 'surface/face.dart';
import 'surface/surface.dart';
import 'theme/theme.dart';

// Not exported.

/// Draws a menu, a dialog and a page on their way in once, too faint to be
/// seen, after the first picture stands.
///
/// On the web the graphics card is given the program for a shadow or for a
/// piece that fades when one is first drawn, and that takes longer than a
/// frame. Without this the first menu would open half a second late.
class NothingFirstUse extends StatefulWidget {
  /// Draws them over [child].
  const NothingFirstUse({super.key, required this.child});

  /// The app.
  final Widget child;

  /// Whether it does: on the web, and not in a debug build. Elsewhere the
  /// programs are ready when the app starts.
  static bool isOn = kIsWeb && !kDebugMode;

  @override
  State<NothingFirstUse> createState() => _NothingFirstUseState();
}

class _NothingFirstUseState extends State<NothingFirstUse> {
  final bool _isOn = NothingFirstUse.isOn;

  // What is still to be drawn, and what is drawn now.
  final List<Widget> _left = [
    const _Faint(_Page()),
    const _Faint(_Menu(1)),
    const _Shadow(),
    const _Bar(0),
    const _Bar(30.4),
    const _Bar(48.6),
    const _Faint(_Menu(0.5)),
    const _Faint(_Dialog(0.5)),
    const _Faint(_Dialog(1)),
  ];
  Widget? _now;

  // It waits until the page itself is drawn: until frames come quickly.
  Duration _last = Duration.zero;
  int _quick = 0, _waited = 0;

  // Each stays for two frames: the web leaves one out when it is late.
  bool _again = false;

  // Frames it still leaves to a finger and to what that has set going.
  int _busy = 0;

  @override
  void initState() {
    super.initState();
    if (!_isOn) return;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_touched);
    _next();
  }

  @override
  void dispose() {
    if (_isOn) {
      GestureBinding.instance.pointerRouter.removeGlobalRoute(_touched);
    }
    super.dispose();
  }

  void _touched(PointerEvent event) {
    if (event is! PointerHoverEvent) _busy = 40;
  }

  void _next() => SchedulerBinding.instance
    ..addPostFrameCallback((_) {
      if (mounted) _step();
    })
    ..scheduleFrame();

  void _step() {
    final now = SchedulerBinding.instance.currentSystemFrameTimeStamp;
    _quick = now - _last < const Duration(milliseconds: 40) ? _quick + 1 : 0;
    _last = now;
    if (_busy > 0) {
      _busy--;
      if (_now case final now?) {
        _left.insert(0, now);
        setState(() => _now = null);
      }
      return _next();
    }
    if (_now == null && _quick < 4 && _waited++ < 60) return _next();
    if (_now != null && !_again) {
      _again = true;
      return _next();
    }
    _again = false;
    setState(() => _now = _left.isEmpty ? null : _left.removeAt(0));
    if (_now != null) _next();
  }

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topLeft,
    fit: StackFit.expand,
    children: [
      widget.child,
      if (_now case final now?)
        IgnorePointer(child: ExcludeSemantics(child: now)),
    ],
  );
}

class _Faint extends StatelessWidget {
  const _Faint(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 1 / 255,
    child: Center(child: child),
  );
}

// The shadow of a menu that stands open, right on the window.
class _Shadow extends StatelessWidget {
  const _Shadow();

  @override
  Widget build(BuildContext context) => const Center(
    child: NothingSurface(
      face: NothingFace(fill: _clear, radius: 16, lift: 32, opacity: 0.022),
      child: SizedBox(width: 200, height: 160),
    ),
  );
}

// The bar at the foot, blurred, on its way out of the window, and what a title
// fades into, between two pixels.
class _Bar extends StatelessWidget {
  const _Bar(this.down);

  final double down;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(0.4, down),
    child: Column(
      children: [
        const SizedBox(
          height: 72,
          width: double.infinity,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x01808080), Color(0x01808080), _clear],
                stops: [0, 0.78, 1],
              ),
            ),
          ),
        ),
        const Spacer(),
        ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: nothingBarBlur,
            child: const NothingSurface(
              face: NothingFace(
                fill: Color(0x01808080),
                line: Color(0x01808080),
                radius: 32,
              ),
              child: SizedBox(width: 280, height: 64),
            ),
          ),
        ),
      ],
    ),
  );
}

const Color _clear = Color(0x00808080);

class _Menu extends StatelessWidget {
  const _Menu(this.way);

  final double way;

  @override
  Widget build(BuildContext context) => NothingMenuPanel(
    animation: AlwaysStoppedAnimation(way),
    child: SizedBox(
      width: 200,
      height: 160,
      child: Text('A', style: NothingTheme.of(context).textTheme.body),
    ),
  );
}

class _Dialog extends StatelessWidget {
  const _Dialog(this.way);

  final double way;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, const [], const {});
    return ColoredBox(
      color: part.colors.scrim,
      child: Center(
        child: NothingOpening(
          part: part,
          animation: AlwaysStoppedAnimation(way),
          from: 1.1,
          face: NothingFace(
            fill: part.colors.card,
            radius: part.corners.dialog,
          ),
          child: SizedBox(
            width: 320,
            height: 180,
            child: Text('A', style: part.type.headline),
          ),
        ),
      ),
    );
  }
}

// A page halfway in: a card, a field and a button on its ground.
class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, const [], const {});
    Widget piece(NothingFace face, double height) => NothingSurface(
      face: face,
      child: SizedBox(
        width: 300,
        height: height,
        child: Text('A', style: part.type.body),
      ),
    );
    return ColoredBox(
      color: part.colors.page,
      child: SizedBox.expand(
        child: Transform.translate(
          offset: const Offset(20.4, 0),
          child: Column(
            children: [
              piece(NothingFace(fill: part.colors.card, radius: 16), 120),
              piece(
                NothingFace(
                  fill: part.colors.page,
                  radius: 12,
                  line: part.colors.line,
                ),
                48,
              ),
              piece(NothingFace(fill: part.colors.ink, radius: 24), 48),
            ],
          ),
        ),
      ),
    );
  }
}
