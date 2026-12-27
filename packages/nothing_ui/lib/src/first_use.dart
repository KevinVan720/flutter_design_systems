import 'package:flutter/widgets.dart';

import 'parts/common.dart';
import 'parts/navigation.dart';
import 'parts/opening.dart';
import 'surface/face.dart';
import 'surface/surface.dart';

// Not exported.

/// What the web draws once ahead, unseen: a piece on its way in over a dimmed
/// page. Without it the first menu, dialog or page would open late.
///
/// Each piece here and in [nothingDrawnAheadOnWindow] brings one new thing for
/// the graphics card, so that none makes the page wait for several at once.
final List<WidgetBuilder> nothingDrawnAhead = [(_) => const _Dialog()];

/// The same right on the window, in the first swipe: what a title fades into,
/// between two pixels, and the bar at the foot as it leaves.
final List<WidgetBuilder> nothingDrawnAheadOnWindow = [
  (_) => const _Fade(),
  (_) => const _Bar(),
];

const Color _faint = Color(0x01808080);

class _Dialog extends StatelessWidget {
  const _Dialog();

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, const [], const {});
    return ColoredBox(
      color: part.colors.scrim,
      child: Center(
        child: NothingOpening(
          part: part,
          animation: const AlwaysStoppedAnimation(0.5),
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

class _Fade extends StatelessWidget {
  const _Fade();

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(0.4, 0.4),
    child: const Align(
      alignment: Alignment.topCenter,
      child: SizedBox(
        height: 72,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_faint, _faint, Color(0x00808080)],
              stops: [0, 0.78, 1],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar();

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: const Offset(0.4, 30.4),
    child: Align(
      alignment: Alignment.bottomCenter,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: BackdropFilter(
          filter: nothingBarBlur,
          child: const NothingSurface(
            face: NothingFace(fill: _faint, line: _faint, radius: 32),
            child: SizedBox(width: 280, height: 64),
          ),
        ),
      ),
    ),
  );
}
