import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/drift.dart';
import '../light/face.dart';
import '../light/sight.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart';

/// How far some work has come: a thin bar, lit toward its end.
///
/// With a null [value] a lit piece runs along it; under Reduce Motion it
/// stands still.
///
/// {@category Feedback}
class AuroraProgressBar extends StatefulWidget {
  /// A bar at [value], 0 to 1.
  const AuroraProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How far it has come, 0 to 1; null when nobody knows.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [AuroraThemeData.progressStyle]: the light, the value's bar
  /// ([AuroraStyle.backgroundColor]) and the least size, whose height is the
  /// bar's.
  final AuroraStyle? style;

  @override
  State<AuroraProgressBar> createState() => _AuroraProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}

class _AuroraProgressBarState extends State<AuroraProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..addListener(_ran);

  // Whether a bar nobody knows the end of may run: not on a covered page.
  bool _runs = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aim();
  }

  @override
  void didUpdateWidget(AuroraProgressBar old) {
    super.didUpdateWidget(old);
    _aim();
  }

  void _aim() {
    final runs =
        widget.value == null &&
        !rawReduceMotionOf(context) &&
        AuroraSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    if (runs) {
      AuroraDrift.add(_look);
      _run.repeat();
    } else {
      AuroraDrift.remove(_look);
      _run.stop();
    }
  }

  bool get _inView => switch (context.findRenderObject()) {
    final RenderBox box => auroraInView(box),
    _ => false,
  };

  // It rests while it is scrolled away, and goes on when it is back.
  void _ran() {
    if (!_inView) _run.stop();
  }

  void _look(double ms) {
    if (!_run.isAnimating && _inView) _run.repeat();
  }

  @override
  void dispose() {
    AuroraDrift.remove(_look);
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.semanticLabel,
    builder: (context, details) {
      final part = AuroraPart(context, [
        widget.style,
        AuroraTheme.of(context).progressStyle,
      ], const {});
      final height = part.look.minimumSize?.height ?? 4;
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: part.look.minimumSize?.width ?? 40,
          minHeight: height,
          maxHeight: height,
        ),
        child: _bar(context, part, height, details.fraction),
      );
    },
  );

  Widget _bar(
    BuildContext context,
    AuroraPart part,
    double height,
    double? fraction,
  ) {
    Widget from(double start, double end) => AuroraValueTrack(
      part: part,
      start: start,
      fraction: end,
      thickness: height,
    );
    final still = rawReduceMotionOf(context);
    if (fraction != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween(end: fraction),
        duration: still ? Duration.zero : const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => from(0, value),
      );
    }
    if (still) return from(0.3, 0.7);
    return AnimatedBuilder(
      animation: _run,
      builder: (context, _) {
        final head = Curves.easeInOut.transform(_run.value) * 1.4;
        return from((head - 0.4).clamp(0.0, 1.0), head.clamp(0.0, 1.0));
      },
    );
  }
}

/// Work whose end nobody knows: a small ring with light running round it, or
/// a white line without light.
///
/// {@category Feedback}
class AuroraSpinner extends StatelessWidget {
  /// A ring [size] across.
  const AuroraSpinner({
    super.key,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// How wide it is.
  final double size;

  /// What a screen reader says; the localized "Loading" when null.
  final String? semanticLabel;

  /// Its look over [AuroraThemeData.progressStyle]: the light.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = AuroraPart(context, [
        style,
        AuroraTheme.of(context).progressStyle,
      ], const {});
      return AuroraSurface(
        face: AuroraFace(
          fill: part.colors.raised,
          hairline: 0.16,
          radius: size / 2,
        ),
        effects: part.effects,
        busy: true,
        child: SizedBox.square(dimension: size),
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('size', size, defaultValue: 20.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null));
  }
}
