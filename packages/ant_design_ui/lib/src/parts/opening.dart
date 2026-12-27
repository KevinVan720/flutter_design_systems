import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/shape.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

// How what stands over a page comes and goes. Not exported.

/// A list or a small panel beside what opened it.
const RawMotion antPopoverMotion = RawMotion.timed(
  duration: antMid,
  curve: antEaseOutQuint,
  reverseCurve: FlippedCurve(antEaseInQuint),
);

/// A dialog.
const RawMotion antModalMotion = RawMotion.timed(
  duration: antSlow,
  reverseDuration: antMid,
  curve: Curves.linear,
);

/// A dialog's way out.
const RawMotion antModalExit = RawMotion.timed(duration: antMid);

/// What rises from a phone's foot.
const RawMotion antPopupMotion = RawMotion.spring(
  dampingRatio: 1.37,
  stiffness: 750,
);

/// [child], which unrolls from the side of what opened it as it fades in, or
/// grows from its corner where it stands beside it. Not exported.
class AntUnrolling extends StatelessWidget {
  /// Opens [child] at [info].
  const AntUnrolling({super.key, required this.info, required this.child});

  /// Where it stands.
  final RawPopoverInfo info;

  /// What opens.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = rawReduceMotionOf(context);
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final (beside, from) = switch (info.side) {
      RawPopoverSide.below => (false, Alignment.topCenter),
      RawPopoverSide.above => (false, Alignment.bottomCenter),
      RawPopoverSide.end => (
        true,
        ltr ? Alignment.topLeft : Alignment.topRight,
      ),
      RawPopoverSide.start => (
        true,
        ltr ? Alignment.topRight : Alignment.topLeft,
      ),
    };
    return AnimatedBuilder(
      animation: info.animation,
      child: child,
      builder: (context, child) {
        final t = info.animation.value.clamp(0.0, 1.0);
        final scale = still ? 1.0 : 0.8 + 0.2 * t;
        return Opacity(
          opacity: t,
          child: Transform.scale(
            scaleX: beside ? scale : 1,
            scaleY: scale,
            alignment: from,
            child: child,
          ),
        );
      },
    );
  }
}

/// The piece a list or a small panel stands on. Not exported.
class AntFloating extends StatelessWidget {
  /// A piece holding [child].
  const AntFloating({
    super.key,
    this.info,
    required this.layers,
    this.padding = EdgeInsets.zero,
    this.fill,
    required this.child,
  });

  /// Where it stands; null for one that is always open.
  final RawPopoverInfo? info;

  /// Its styles, the first wins.
  final List<AntStyle?> layers;

  /// The room inside it.
  final EdgeInsetsGeometry padding;

  /// Its colour; the theme's for what stands over a page when null.
  final Color? fill;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, layers, const {});
    final c = part.colors;
    final at = info;
    final face = AntFace(
      fill: fill ?? c.elevated,
      radius: part.corners.lg,
      shadows: AntElevation.floating.shadows(isDark: c.isDark),
    );
    final piece = DefaultTextStyle(
      style: part.text(part.type.base, part.ink(c.text)),
      child: IconTheme.merge(
        data: IconThemeData(color: part.iconInk(c.text)),
        child: part.surface(
          face,
          child: ClipRRect(
            borderRadius: part.cornersOf(face),
            child: Padding(padding: part.padding(padding), child: child),
          ),
        ),
      ),
    );
    return at == null ? piece : AntUnrolling(info: at, child: piece);
  }
}

/// [child] in the theme of [context], for a route that stands over the page:
/// it looks as the page it was opened from does.
Widget antThemed(AntThemeData theme, Widget child) =>
    AntTheme(data: theme, child: child);

/// [child] while it opens and closes in height: what a row unrolls under
/// itself. Not exported.
class AntUnfold extends StatefulWidget {
  /// Shows [child] while it is [open].
  const AntUnfold({super.key, required this.open, required this.child});

  /// Whether it shows.
  final bool open;

  /// What is in it.
  final Widget child;

  @override
  State<AntUnfold> createState() => _AntUnfoldState();
}

class _AntUnfoldState extends State<AntUnfold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _way = AnimationController(
    vsync: this,
    duration: antMid,
    value: widget.open ? 1 : 0,
  );

  @override
  void didUpdateWidget(AntUnfold old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    if (rawReduceMotionOf(context)) {
      _way.value = widget.open ? 1 : 0;
    } else {
      widget.open ? _way.forward() : _way.reverse();
    }
  }

  @override
  void dispose() {
    _way.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _way,
    child: widget.child,
    builder: (context, child) {
      if (_way.isDismissed) return const SizedBox(width: double.infinity);
      if (_way.isCompleted) return child!;
      final t = antEase.transform(_way.value);
      return ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: t,
          child: Opacity(opacity: t, child: child),
        ),
      );
    },
  );
}
