import 'package:flutter/widgets.dart';

import 'parts/common.dart';
import 'parts/opening.dart';
import 'surface/face.dart';
import 'surface/surface.dart';

// Not exported.

/// What the web draws once ahead, unseen: pieces on their way in over a dimmed
/// page. Without them the first menu, dialog or page would open late.
///
/// Each piece here and in [spectrumDrawnAheadOnWindow] brings one new thing for
/// the graphics card, so that none makes the page wait for several at once.
final List<WidgetBuilder> spectrumDrawnAhead = [
  (_) => const _Dialog(),
  (_) => const _Menu(),
];

/// The same right on the window, in the first swipe: what a page fades into at
/// its edge, between two pixels.
final List<WidgetBuilder> spectrumDrawnAheadOnWindow = [(_) => const _Fade()];

const Color _faint = Color(0x01808080);

class _Dialog extends StatelessWidget {
  const _Dialog();

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, const [], const {});
    return ColoredBox(
      color: part.colors.scrim,
      child: Center(
        child: SpectrumOpening(
          animation: const AlwaysStoppedAnimation(0.5),
          from: const Offset(0, 20),
          child: SpectrumSurface(
            face: SpectrumFace(
              fill: part.colors.layer2,
              radius: part.corners.panel,
            ),
            child: SizedBox(
              width: 320,
              height: 180,
              child: Text('A', style: part.type.title.l),
            ),
          ),
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu();

  @override
  Widget build(BuildContext context) => const Align(
    alignment: Alignment.topLeft,
    child: SpectrumOpening(
      animation: AlwaysStoppedAnimation(0.5),
      from: Offset(0, -4),
      child: SpectrumFloating(
        layers: [],
        child: SizedBox(width: 200, height: 120),
      ),
    ),
  );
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
