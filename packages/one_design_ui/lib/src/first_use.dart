import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'face/face.dart';
import 'face/fading.dart';
import 'face/glow.dart';
import 'face/surface.dart';
import 'icons/icons.dart';
import 'parts/button.dart';
import 'parts/card.dart';
import 'parts/choices.dart';
import 'parts/common.dart';
import 'parts/select.dart';
import 'theme/theme.dart';

// Not exported.

/// Draws each kind of piece that lets the page through once, too faint to be
/// seen, after the first picture stands: on the web the first swipe doesn't
/// wait for it then.
///
/// Until that is done nothing shows through the pieces of [child], so that the
/// first picture doesn't wait for it either.
class OneFirstUse extends StatefulWidget {
  /// Draws them over [child].
  const OneFirstUse({super.key, required this.child});

  /// The app.
  final Widget child;

  /// Whether it does, as [RawDrawAhead.enabled].
  static bool isOn = kIsWeb && !kDebugMode;

  @override
  State<OneFirstUse> createState() => _OneFirstUseState();
}

class _OneFirstUseState extends State<OneFirstUse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _through = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: OneFirstUse.isOn ? 0 : 1,
  );

  // What a page and its foot need: once these are drawn its pieces let through
  // what lies behind them.
  static const List<Widget> _first = [_Page(), _Page(foot: true)];

  // Then what a scroll needs, a press, a menu and a dialog. One new kind in each:
  // a finger that comes down in between waits for the frame it is in.
  static const List<Widget> _then = [
    _Page(head: true),
    _Page(foot: true, isDown: true),
    _Page(foot: true, over: _Opening(0.3)),
    _Page(foot: true, over: _Opening(1)),
    _Page(head: true, over: _Dialog()),
  ];

  static List<WidgetBuilder> _built(List<Widget> pieces) => [
    for (final piece in pieces) (_) => piece,
  ];

  late final List<WidgetBuilder> _pieces = [
    ..._built(_first),
    (_) => _Then(_through.forward),
    ..._built(_then),
  ];

  @override
  void dispose() {
    _through.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawDrawAhead(
    enabled: OneFirstUse.isOn,
    pieces: _pieces,
    child: OneThrough(far: _through, child: widget.child),
  );
}

// Does [then] once it is drawn.
class _Then extends StatefulWidget {
  const _Then(this.then);

  final VoidCallback then;

  @override
  State<_Then> createState() => _ThenState();
}

class _ThenState extends State<_Then> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.then());
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

// A page of its own on a soft colour, with cards that a scroll has left between two
// pixels, and on it what fades at its [head], or the bar at its [foot].
class _Page extends StatelessWidget {
  const _Page({
    this.head = false,
    this.foot = false,
    this.isDown = false,
    this.over,
  });

  // Whether a finger is on the bar.
  final bool head, foot, isDown;

  // What has opened over it.
  final Widget? over;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final page = theme.colors.page;
    return RawBackdropScope(
      color: page,
      child: OneGlowGround(
        glow: const OneGlow(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(10, 24.4, 10, 50),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [_Card(), _Card()],
              ),
            ),
            if (head) ...[
              Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: 90,
                  width: double.infinity,
                  child: CustomPaint(painter: _WayOut(page)),
                ),
              ),
              const Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(0, 6, 12, 0),
                  child: _Glass(width: 84, height: 48),
                ),
              ),
              Center(
                child: Opacity(
                  opacity: 0.5,
                  child: Transform.translate(
                    offset: const Offset(0, 0.4),
                    child: Text('08', style: theme.textTheme.largeTitle),
                  ),
                ),
              ),
            ],
            if (foot) ...[
              Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: OneFootFade(OneGroundLook.plain(page)),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 22),
                  child: BackdropGroup(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        _Glass(width: 300, isDown: isDown),
                        const _Glass(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
            ?over,
          ],
        ),
      ),
    );
  }
}

// A card with words, an icon, a box to tick and two buttons.
class _Card extends StatelessWidget {
  const _Card();

  @override
  Widget build(BuildContext context) => const OneCard(
    child: Row(
      spacing: 8,
      children: [
        _icon,
        OneCheckbox(value: false, onChanged: _choose),
        Expanded(child: Text('08')),
        OneButton.primary(onPressed: _nothing, child: Text('08')),
        OneButton(onPressed: _nothing, child: Text('08')),
      ],
    ),
  );
}

void _nothing() {}

void _choose(bool? _) {}

const _icon = OneIcon(OneIcons.back);

// A bar or a button that floats, with an icon.
class _Glass extends StatelessWidget {
  const _Glass({this.width = 56, this.height = 56, this.isDown = false});

  final double width, height;

  // Whether a finger is on it.
  final bool isDown;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], const {});
    final isBar = width > height;
    final piece = OneSurface(
      feel: part.feel,
      face: OneFace(
        fill: part.colors.bar,
        radius: isBar && part.feel.corners! == 0 ? 0 : 100,
        through: isBar ? OneFace.barThrough : OneFace.buttonThrough,
        lift: OneLift.low,
      ),
      child: SizedBox(
        width: width,
        height: height,
        child: const Center(child: _icon),
      ),
    );
    return isDown ? Transform.scale(scale: 0.963, child: piece) : piece;
  }
}

// A search half there over a dimmed page: a dialog from side to side, right under
// the buttons at the page's head.
class _Dialog extends StatelessWidget {
  const _Dialog();

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, const [], const {});
    return ColoredBox(
      color: part.colors.scrim,
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 79, 16, 0),
          child: OneFading(
            opacity: const AlwaysStoppedAnimation(0.5),
            child: OneSurface(
              feel: part.feel,
              face: OneFace(
                fill: part.colors.menu,
                radius: 28 * part.feel.corners!,
                smooth: OneFace.running,
                through: OneFace.barThrough,
                lift: OneLift.high,
              ),
              child: const SizedBox(
                width: 560,
                height: 420,
                child: Center(child: Text('08')),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// A menu on its way out of a button, over the bar at the foot, with two
// rows, one under a finger.
class _Opening extends StatelessWidget {
  const _Opening(this.way);

  final double way;

  @override
  Widget build(BuildContext context) {
    // Over the end of the bar and the button beside it.
    final size = MediaQuery.sizeOf(context);
    final box = Rect.fromLTWH(size.width - 224, size.height - 270, 204, 240);
    return Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: EdgeInsets.only(
          left: math.max(0, box.left),
          top: math.max(0, box.top),
        ),
        child: OneMenuPanel(
          info: RawPopoverInfo(
            side: RawPopoverSide.below,
            anchorRect: box.topLeft & const Size(132, 40),
            surfaceRect: _Fixed(box),
            maxSize: const Size(300, 600),
            animation: AlwaysStoppedAnimation(way),
            close: _nothing,
          ),
          child: const SizedBox(
            width: 204,
            height: 240,
            child: Column(
              children: [
                OneMenuRow(leading: _icon, label: Text('08')),
                OneMenuRow(
                  leading: _icon,
                  label: Text('08'),
                  states: {WidgetState.pressed},
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Fixed extends ValueListenable<Rect?> {
  const _Fixed(this.value);

  @override
  final Rect value;

  @override
  void addListener(VoidCallback listener) {}

  @override
  void removeListener(VoidCallback listener) {}
}

class _WayOut extends CustomPainter {
  const _WayOut(this.page);

  final Color page;

  @override
  void paint(Canvas canvas, Size size) =>
      onePaintWayOut(canvas, Offset.zero & size, page, 1);

  @override
  bool shouldRepaint(_WayOut old) => page != old.page;
}
