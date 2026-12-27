import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show HyperTurning;
import 'common.dart';
import 'slider.dart';

/// How far some work has come: a thin grey bar filled with the accent.
///
/// With a null [value] a piece of the accent runs along it; under Reduce Motion
/// it stands still.
///
/// {@category Feedback}
class HyperProgressBar extends StatefulWidget {
  /// A bar at [value], 0 to 1.
  const HyperProgressBar({
    super.key,
    required this.value,
    this.semanticLabel,
    this.style,
  });

  /// How far it has come, 0 to 1; null when nobody knows.
  final double? value;

  /// What a screen reader calls it.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.progressStyle]: the levers, the value's bar
  /// ([HyperStyle.backgroundColor]) and the least size, whose height is the
  /// bar's.
  final HyperStyle? style;

  @override
  State<HyperProgressBar> createState() => _HyperProgressBarState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, ifNull: 'unknown'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

class _HyperProgressBarState extends State<HyperProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1250),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _aim();
  }

  @override
  void didUpdateWidget(HyperProgressBar old) {
    super.didUpdateWidget(old);
    _aim();
  }

  void _aim() {
    final runs = widget.value == null && !rawReduceMotionOf(context);
    if (runs == _run.isAnimating) return;
    runs ? _run.repeat() : _run.stop();
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RawProgress(
    value: widget.value,
    semanticLabel: widget.semanticLabel,
    builder: (context, details) {
      final part = HyperPart(context, [
        widget.style,
        HyperTheme.of(context).progressStyle,
      ], const {});
      final height = part.look.minimumSize?.height ?? 6;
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
    HyperPart part,
    double height,
    double? fraction,
  ) {
    Widget from(double start, double end) => HyperValueTrack(
      part: part,
      start: start,
      fraction: end,
      thickness: height,
    );
    final still = rawReduceMotionOf(context);
    if (fraction != null) {
      return HyperSprung(
        value: fraction,
        motion: HyperMotion.fold,
        builder: (context, value, _) => from(0, value.clamp(0.0, 1.0)),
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

/// Work whose end nobody knows: a fine ring with a dot running round in it.
///
/// {@category Feedback}
class HyperSpinner extends StatelessWidget {
  /// A ring [size] across.
  const HyperSpinner({
    super.key,
    this.size = 20,
    this.semanticLabel,
    this.style,
  });

  /// How wide it is.
  final double size;

  /// What a screen reader says; the localized "Loading" when null.
  final String? semanticLabel;

  /// Its look over [HyperThemeData.progressStyle]: the levers;
  /// [HyperStyle.foregroundColor] is the ring's colour.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) => RawProgress(
    value: null,
    semanticLabel:
        semanticLabel ?? RawWidgetsLocalizations.of(context).loadingLabel,
    builder: (context, _) {
      final part = HyperPart(context, [
        style,
        HyperTheme.of(context).progressStyle,
      ], const {});
      return HyperTurning(
        size: size,
        color: part.look.foregroundColor ?? part.colors.inkMuted,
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
