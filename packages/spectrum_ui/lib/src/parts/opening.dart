import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import 'common.dart';

// How what stands over a page comes and goes. Not exported.

/// A menu or a popover: from 4 nearer to what opened it.
const RawMotion spectrumOpeningMotion = RawMotion.timed(
  duration: Duration(milliseconds: 200),
  reverseDuration: Duration(milliseconds: 200),
  curve: spectrumEaseOut,
  reverseCurve: spectrumEaseIn,
);

/// A dialog: up from 20 lower, after the page has begun to darken.
const RawMotion spectrumDialogMotion = RawMotion.timed(
  duration: Duration(milliseconds: 410),
  reverseDuration: Duration(milliseconds: 130),
  curve: Curves.linear,
);

/// A dialog's way out.
const RawMotion spectrumDialogExit = RawMotion.timed(
  duration: Duration(milliseconds: 130),
);

/// [child], which fades in as [animation] runs and moves to its place from
/// [from] away. Not exported.
class SpectrumOpening extends StatelessWidget {
  /// Opens [child].
  const SpectrumOpening({
    super.key,
    required this.animation,
    required this.from,
    this.wait = 0,
    required this.child,
  });

  /// How open it is; always, when null.
  final Animation<double>? animation;

  /// How far from its place it starts.
  final Offset from;

  /// The share of the way in that passes before it starts.
  final double wait;

  /// What opens.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final way = animation;
    if (way == null) return child;
    double at() {
      final value = way.value.clamp(0.0, 1.0);
      if (wait == 0 || way.status == AnimationStatus.reverse) return value;
      return ((value - wait) / (1 - wait)).clamp(0.0, 1.0);
    }

    final still = rawReduceMotionOf(context);
    return AnimatedBuilder(
      animation: way,
      child: child,
      builder: (context, child) {
        final t = at();
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: still ? Offset.zero : from * (1 - t),
            child: child,
          ),
        );
      },
    );
  }
}

/// Where a piece that stands at [info]'s side of what opened it comes from.
Offset spectrumOpensFrom(RawPopoverInfo info, TextDirection direction) =>
    switch (info.side) {
      RawPopoverSide.below => const Offset(0, -4),
      RawPopoverSide.above => const Offset(0, 4),
      RawPopoverSide.start => Offset(
        direction == TextDirection.ltr ? 4 : -4,
        0,
      ),
      RawPopoverSide.end => Offset(direction == TextDirection.ltr ? -4 : 4, 0),
    };

/// The piece a menu or a popover stands on. Not exported.
class SpectrumFloating extends StatelessWidget {
  /// A piece holding [child].
  const SpectrumFloating({
    super.key,
    this.info,
    required this.layers,
    this.padding = EdgeInsets.zero,
    this.clip = false,
    required this.child,
  });

  /// Where it stands; null for one that is always open.
  final RawPopoverInfo? info;

  /// Its styles, the first wins.
  final List<SpectrumStyle?> layers;

  /// The room inside it.
  final EdgeInsetsGeometry padding;

  /// Whether [child] reaches its corners, and is cut there.
  final bool clip;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, layers, const {});
    final c = part.colors;
    final at = info;
    final inner = Padding(padding: part.padding(padding), child: child);
    final piece = SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: c.layer2,
          line: c.isDark ? c.gray[200] : null,
          lineOutside: true,
          radius: part.corners.menu,
          elevation: SpectrumElevation.elevated,
        ),
      ),
      child: clip
          ? ClipRRect(
              borderRadius:
                  part.look.borderRadius?.resolve(part.direction) ??
                  BorderRadius.circular(part.corners.menu),
              child: inner,
            )
          : inner,
    );
    final words = DefaultTextStyle(
      style: part.text(part.words, part.ink(c.body)),
      child: IconTheme.merge(
        data: IconThemeData(color: part.iconInk(c.body), size: part.line),
        child: piece,
      ),
    );
    if (at == null) return words;
    return SpectrumOpening(
      animation: at.animation,
      from: spectrumOpensFrom(at, part.direction),
      child: words,
    );
  }
}
