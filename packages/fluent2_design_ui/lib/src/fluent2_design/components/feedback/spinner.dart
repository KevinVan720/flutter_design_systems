import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../theme.dart';

import 'package:ui_core/ui_core.dart';

import '../../styled.dart';
import '../../parts/ring_painter.dart';
import '../../parts/words.dart';

/// The size of a [Fluent2Spinner].
enum Fluent2SpinnerSize {
  /// 16 wide.
  extraTiny(16, 2),

  /// 20 wide.
  tiny(20, 2),

  /// 24 wide.
  extraSmall(24, 2),

  /// 28 wide.
  small(28, 3),

  /// 32 wide, the default.
  medium(32, 3),

  /// 36 wide.
  large(36, 3),

  /// 40 wide.
  extraLarge(40, 4),

  /// 44 wide.
  huge(44, 4);

  /// A size from its measures.
  const Fluent2SpinnerSize(this.side, this.stroke);

  /// The width and height.
  final double side;

  /// The thickness of the ring.
  final double stroke;
}

/// A ring that turns while something loads. With a [value] it shows how far
/// something is instead. For a bar, use [Fluent2ProgressBar].
///
/// ```dart
/// Fluent2Spinner(label: Text('Loading files'))
/// ```
class Fluent2Spinner extends StatefulWidget {
  /// A spinner that turns, or a ring filled to [value].
  const Fluent2Spinner({
    this.size = Fluent2SpinnerSize.medium,
    this.label,
    this.below = true,
    this.inverted = false,
    this.value,
    this.style,
    super.key,
  }) : assert(
         value == null || (value >= 0 && value <= 1),
         'a spinner\'s progress between 0 and 1',
       );

  /// Fluent's `size`: how large it turns.
  final Fluent2SpinnerSize size;

  /// The text next to the ring; when null, a screen reader says "Loading" in
  /// the app's language.
  final Widget? label;

  /// Whether the label is below the ring; false puts it after the ring.
  final bool below;

  /// Whether it is on the brand colour, which makes it light.
  final bool inverted;

  /// How far it is, from 0 to 1; null lets it turn.
  final double? value;

  /// Its style, over [Fluent2ComponentThemes.spinner], around the whole
  /// component; see [Fluent2Styled].
  final Fluent2Style? style;

  @override
  State<Fluent2Spinner> createState() => _Fluent2SpinnerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
    );
    properties
      ..add(
        EnumProperty<Fluent2SpinnerSize>(
          'size',
          size,
          defaultValue: Fluent2SpinnerSize.medium,
        ),
      )
      ..add(fluent2WidgetProperty('label', label, defaultValue: null))
      ..add(FlagProperty('below', value: below, ifFalse: 'below: false'))
      ..add(FlagProperty('inverted', value: inverted, ifTrue: 'inverted'))
      ..add(DoubleProperty('value', value, defaultValue: null));
  }
}

class _Fluent2SpinnerState extends State<Fluent2Spinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  // Run from build: iOS's Reduce Motion arrives as a build alone.
  void _drive() {
    if (widget.value != null || !Fluent2Motion.on(context)) {
      if (_turn.isAnimating) _turn.stop();
    } else if (!_turn.isAnimating) {
      _turn.repeat();
    }
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Fluent2Styled(
    layers: [widget.style, context.fluent2Theme.components.spinner],
    child: _buildPart(context),
  );

  Widget _buildPart(BuildContext context) {
    _drive();
    final t = context.fluent2Theme;
    final track = widget.inverted
        ? t.colors.neutralStrokeAlpha2
        : t.colors.brandStroke2Contrast;
    final arc = widget.inverted
        ? t.colors.neutralStrokeOnBrand2
        : t.colors.brandStroke1;
    final s = widget.size;
    final value = widget.value?.clamp(0.0, 1.0);
    final ring = SizedBox.square(
      dimension: s.side,
      child: value != null
          // A determinate ring eases to each new value.
          ? TweenAnimationBuilder<double>(
              tween: Tween<double>(end: value),
              duration: Fluent2Motion.on(context)
                  ? t.motion.normal
                  : Duration.zero,
              curve: t.motion.decelerateMid,
              builder: (context, shown, _) => CustomPaint(
                painter: Fluent2RingPainter(
                  phase: 0.25,
                  track: track,
                  arc: arc,
                  stroke: s.stroke,
                  fraction: shown,
                ),
              ),
            )
          : AnimatedBuilder(
              animation: _turn,
              builder: (context, _) => CustomPaint(
                painter: Fluent2RingPainter(
                  phase: Fluent2Motion.on(context) ? _turn.value : 0.25,
                  track: track,
                  arc: arc,
                  stroke: s.stroke,
                ),
              ),
            ),
    );
    final label = widget.label;
    final words = label == null
        ? null
        : fluent2Text(
            label,
            textAlign: TextAlign.center,
            style: t.body1.c(
              widget.inverted
                  ? t.colors.neutralForegroundStaticInverted
                  : t.textPrimary,
            ),
          );
    return Semantics(
      // Work under way is announced as it starts; a meter is read when
      // reached, its share as its value.
      liveRegion: value == null,
      label:
          fluent2PlainText(label) ??
          RawWidgetsLocalizations.of(context).loadingLabel,
      value: value == null
          ? null
          : RawWidgetsLocalizations.of(context).formatPercent(value),
      excludeSemantics: true,
      child: words == null
          ? ring
          : widget.below
          ? Column(
              mainAxisSize: MainAxisSize.min,
              spacing: t.spacing.s,
              children: [ring, words],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: t.spacing.s,
              children: [
                ring,
                Flexible(child: words),
              ],
            ),
    );
  }
}
