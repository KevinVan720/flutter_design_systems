import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/surface.dart';
import '../theme/motion.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A slider for choosing a value. With a few [divisions] it has a dot for each
/// step. From [warnFrom] on the bar is red, for more than is good.
///
/// ```dart
/// OneSlider(
///   value: hours,
///   max: 12,
///   divisions: 12,
///   label: '${hours.round()} h',
///   semanticLabel: 'Hours a day',
///   onChanged: (value) => setState(() => hours = value),
/// )
/// ```
///
/// {@category Inputs}
class OneSlider extends StatelessWidget {
  /// A slider with [value], between [min] and [max].
  const OneSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.warnFrom,
    this.label,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(min < max, 'min is below max');

  /// The value.
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How many steps it has; null for none.
  final int? divisions;

  /// The value from which the bar is red; null for none.
  final double? warnFrom;

  /// The text above the knob while it moves, such as the value.
  final String? label;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader reads for a value; null reads it in percent.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its style, over [OneThemeData.sliderStyle]: the bar
  /// ([OneStyle.backgroundColor]) and the middle of the knob
  /// ([OneStyle.iconColor]).
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, OneTheme.of(context).sliderStyle];
    final shown = label;
    final at = OnePart(context, layers, const {}).feel.track!;
    final knob = at + 6 > 20 ? at + 6 : 20.0;
    final stepped = divisions != null && divisions! <= 12;
    return SizedBox(
      height: knob + 16,
      child: RawSlider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        semanticLabel: semanticLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        thumbSize: Size.square(knob),
        trackBuilder: (context, details) {
          final part = OnePart(context, layers, details.states);
          // Held, the bar gets thicker and shows the value by itself.
          return OneSprung(
            value: _isHeld(part) ? 1 : 0,
            motion: OneMotion.grow,
            builder: (context, held, _) => OneValueTrack(
              part: part,
              fraction: details.fraction,
              inset: details.inset,
              thickness: at * (1 + 0.32 * held),
              steps: stepped ? divisions : null,
              warnFrom: warnFrom == null
                  ? null
                  : ((warnFrom! - min) / (max - min)).clamp(0.0, 1.0),
            ),
          );
        },
        thumbBuilder: (context, details) {
          final part = OnePart(context, layers, {
            ...details.states,
            ...details.thumbStates,
          });
          return OneSprung(
            value: _isHeld(part) ? 0 : 1,
            motion: OneMotion.grow,
            // The last of it would be a dark point on the bar.
            builder: (context, shows, child) => Transform.scale(
              scale: shows < 0.1 ? 0 : math.min(shows, 1),
              child: child,
            ),
            child: OneRingKnob(part: part, size: knob, halo: false),
          );
        },
        valueIndicatorBuilder: shown == null
            ? null
            : (context, details) => _Readout(shown),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 1.0))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

bool _isHeld(OnePart part) =>
    !part.isDisabled &&
    (part.isPressed || part.states.contains(WidgetState.dragged));

/// The knob of a slider.
class OneRingKnob extends StatelessWidget {
  /// The knob of [part], [size] wide.
  const OneRingKnob({
    super.key,
    required this.part,
    this.size = 20,
    this.halo = true,
  });

  /// The slider.
  final OnePart part;

  /// Its width.
  final double size;

  /// Whether it has a soft circle around it while it is held.
  final bool halo;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final ring = part.isDisabled ? c.fade(part.accent) : part.accent;
    final held = halo && _isHeld(part);
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned(
          left: -8,
          top: -8,
          right: -8,
          bottom: -8,
          child: OneSprung(
            value: held ? 1 : 0,
            motion: OneMotion.grow,
            effects: true,
            builder: (context, t, _) => DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: part.accent.withValues(alpha: 0.18 * t.clamp(0.0, 1.0)),
              ),
            ),
          ),
        ),
        part.surface(
          OneFace(
            fill: part.look.iconColor ?? c.thumb,
            radius: 100,
            edge: ring,
            edgeWidth: 2,
          ),
          washes: false,
          child: SizedBox.square(dimension: size),
        ),
      ],
    );
  }
}

// The value over the knob, on a small dark piece.
class _Readout extends StatelessWidget {
  const _Readout(this.words);

  final String words;

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    return Padding(
      // Over the line round the knob.
      padding: const EdgeInsets.only(bottom: 8),
      child: OneSurface(
        face: OneFace(fill: theme.colors.toast, radius: 100),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            words,
            style: oneWeight(theme.textTheme.secondary, 600).copyWith(
              color: theme.colors.onToast,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

/// The bar of a slider or of a progress bar.
class OneValueTrack extends StatelessWidget {
  /// A bar that is filled up to [fraction].
  const OneValueTrack({
    super.key,
    required this.part,
    required this.fraction,
    this.start = 0,
    this.inset = 0,
    this.thickness = 11,
    this.steps,
    this.warnFrom,
    this.roundEnd = false,
  });

  /// The component it belongs to.
  final OnePart part;

  /// Where the value ends, from 0 to 1.
  final double fraction;

  /// Where the value starts, from 0 to 1.
  final double start;

  /// How far from the ends of the bar the value can start and end.
  final double inset;

  /// Its height.
  final double thickness;

  /// How many steps there are, each with a dot; null for none.
  final int? steps;

  /// The value from which the empty bar is red, from 0 to 1; null for none.
  final double? warnFrom;

  /// Whether the filled bar has a round end. It is straight where a knob covers
  /// it.
  final bool roundEnd;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final given = part.look.borderRadius?.resolve(part.direction).topLeft.x;
    final radius = given ?? (part.feel.corners == 0 ? 0 : thickness / 2);
    final fill = part.look.backgroundColor ?? part.accent;
    final own = steps;
    // A warm red as quiet beside the empty bar in the dark as in the light.
    final warn = c.isDark
        ? Color.alphaBlend(c.danger.withValues(alpha: 0.35), c.track)
        : const Color(0xFFF7C0BD);
    return Center(
      child: SizedBox(
        height: thickness,
        child: OneSurface(
          feel: part.feel,
          face: OneFace(
            fill: part.isDisabled ? c.fade(c.track) : c.track,
            radius: radius,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            fit: StackFit.expand,
            children: [
              if (warnFrom case final from?)
                ClipRRect(
                  borderRadius: BorderRadius.circular(radius),
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerEnd,
                    widthFactor: 1 - from,
                    child: ColoredBox(
                      color: part.isDisabled ? c.fade(warn) : warn,
                    ),
                  ),
                ),
              // The value ends straight: a knob covers it, or the bar shows it
              // by itself.
              ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: CustomSingleChildLayout(
                  delegate: _ValueLayout(
                    start: start,
                    end: fraction,
                    inset: inset,
                    direction: part.direction,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: part.isDisabled ? c.fade(fill) : fill,
                      borderRadius: roundEnd
                          ? BorderRadius.circular(radius)
                          : null,
                    ),
                  ),
                ),
              ),
              if (own != null)
                CustomPaint(
                  painter: _Dots(
                    steps: own,
                    inset: inset,
                    reached: fraction,
                    on: part.onAccent.withValues(alpha: 0.5),
                    off: Color.lerp(c.track, c.ink, c.isDark ? 0.16 : 0.27)!,
                    direction: part.direction,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends CustomPainter {
  const _Dots({
    required this.steps,
    required this.inset,
    required this.reached,
    required this.on,
    required this.off,
    required this.direction,
  });

  final int steps;
  final double inset, reached;
  final Color on, off;
  final TextDirection direction;

  @override
  void paint(Canvas canvas, Size size) {
    final way = size.width - 2 * inset;
    for (var i = 0; i <= steps; i++) {
      final share = i / steps;
      final x = inset + way * share;
      canvas.drawCircle(
        Offset(
          direction == TextDirection.ltr ? x : size.width - x,
          size.height / 2,
        ),
        size.height * 0.3,
        Paint()..color = share <= reached + 0.001 ? on : off,
      );
    }
  }

  @override
  bool shouldRepaint(_Dots old) =>
      steps != old.steps ||
      inset != old.inset ||
      reached != old.reached ||
      on != old.on ||
      off != old.off ||
      direction != old.direction;
}

class _ValueLayout extends SingleChildLayoutDelegate {
  const _ValueLayout({
    required this.start,
    required this.end,
    required this.inset,
    required this.direction,
  });

  final double start, end, inset;
  final TextDirection direction;

  double _at(double share, double width) => inset + (width - 2 * inset) * share;

  double _from(double width) => start <= 0 ? 0 : _at(start, width);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final w = constraints.maxWidth;
    return BoxConstraints.tightFor(
      // To the middle of the knob, which covers its end.
      width: (_at(end, w) - _from(w)).clamp(0.0, w),
      height: constraints.maxHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final from = _from(size.width);
    return Offset(
      direction == TextDirection.ltr
          ? from
          : size.width - from - childSize.width,
      0,
    );
  }

  @override
  bool shouldRelayout(_ValueLayout old) =>
      old.start != start ||
      old.end != end ||
      old.inset != inset ||
      old.direction != direction;
}
