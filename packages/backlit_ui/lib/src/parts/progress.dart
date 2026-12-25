import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/sight.dart';
import '../light/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart';

/// How far some work has come: a groove in the wall, full of light so far.
///
/// With a null [value] a piece of light runs along it; under Reduce Motion it
/// stands still.
///
/// {@category Feedback}
class BacklitProgressBar extends StatefulWidget {
  /// A bar at [value], 0 to 1.
  const BacklitProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How far it has come, 0 to 1; null when nobody knows.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.progressStyle]: the light, the groove
  /// ([BacklitStyle.backgroundColor]) and the least size, whose height is the
  /// bar's.
  final BacklitStyle? style;

  @override
  State<BacklitProgressBar> createState() => _BacklitProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

class _BacklitProgressBarState extends State<BacklitProgressBar>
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
  void didUpdateWidget(BacklitProgressBar old) {
    super.didUpdateWidget(old);
    _aim();
  }

  void _aim() {
    final runs =
        widget.value == null &&
        !rawReduceMotionOf(context) &&
        BacklitSight.of(context);
    if (runs == _runs) return;
    _runs = runs;
    if (runs) {
      _run.repeat();
    } else {
      _look?.cancel();
      _look = null;
      _run.stop();
    }
  }

  bool get _inView => switch (context.findRenderObject()) {
    final RenderBox box => backlitInView(box),
    _ => false,
  };

  Timer? _look;

  // It rests while it is scrolled away, and goes on when it is back.
  void _ran() {
    if (_inView) return;
    _run.stop();
    _look ??= Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!_inView) return;
      _look?.cancel();
      _look = null;
      _run.repeat();
    });
  }

  @override
  void dispose() {
    _look?.cancel();
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.semanticLabel,
    builder: (context, details) {
      final part = BacklitPart(context, [
        widget.style,
        BacklitTheme.of(context).progressStyle,
      ], const {});
      final height = part.look.minimumSize?.height ?? 8;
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
    BacklitPart part,
    double height,
    double? fraction,
  ) {
    if (fraction != null) {
      return BacklitGroove(part: part, fraction: fraction, thickness: height);
    }
    // A piece of light in a groove that is dark.
    Widget from(double start, double end) => Stack(
      fit: StackFit.expand,
      children: [
        BacklitGroove(part: part, fraction: 0, thickness: height),
        FractionallySizedBox(
          alignment: AlignmentDirectional(
            end - start >= 1 ? 0 : (start / (1 - (end - start))) * 2 - 1,
            0,
          ),
          widthFactor: end - start,
          child: BacklitGroove(part: part, fraction: 1, thickness: height),
        ),
      ],
    );
    final still = rawReduceMotionOf(context);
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

/// Work whose end nobody knows: a small round panel with light running round
/// it, or a line without light.
///
/// {@category Feedback}
class BacklitSpinner extends StatelessWidget {
  /// A ring [size] across.
  const BacklitSpinner({
    super.key,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// How wide it is.
  final double size;

  /// What a screen reader says; the localized "Loading" when null.
  final String? semanticLabel;

  /// Its look over [BacklitThemeData.progressStyle]: the light.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = BacklitPart(context, [
        style,
        BacklitTheme.of(context).progressStyle,
      ], const {});
      return BacklitSurface(
        face: BacklitFace(
          fill: part.colors.raised,
          radius: size / 2,
          gap: 5,
          touch: 0,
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
