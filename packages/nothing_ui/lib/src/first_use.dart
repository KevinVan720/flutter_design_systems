import 'package:flutter/widgets.dart';

import 'parts/common.dart';
import 'parts/navigation.dart';
import 'parts/opening.dart';
import 'parts/select.dart';
import 'surface/face.dart';
import 'surface/surface.dart';
import 'theme/theme.dart';

// Not exported.

/// What the web draws once ahead, unseen: a page on its way in, a menu and a
/// dialog. Without it the first menu would open half a second late.
final List<WidgetBuilder> nothingDrawnAhead = [
  (_) => const Center(child: _Page()),
  (_) => const Center(child: _Menu(1)),
  (_) => const Center(child: _Menu(0.5)),
  (_) => const Center(child: _Dialog(0.5)),
  (_) => const Center(child: _Dialog(1)),
];

/// The same right on the window: a menu's shadow, and the bar at the foot as
/// it leaves.
final List<WidgetBuilder> nothingDrawnAheadOnWindow = [
  (_) => const _Shadow(),
  (_) => const _Bar(0),
  (_) => const _Bar(30.4),
  (_) => const _Bar(48.6),
];

// The shadow of a menu that stands open, right on the window.
class _Shadow extends StatelessWidget {
  const _Shadow();

  @override
  Widget build(BuildContext context) => const Center(
    child: NothingSurface(
      face: NothingFace(fill: _clear, radius: 16, lift: 6, opacity: 0.022),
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
