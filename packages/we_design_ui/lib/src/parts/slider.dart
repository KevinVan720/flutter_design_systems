import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A slider: a thin line, green as far as the value, with a white round knob on
/// it and the value in words at its end.
///
/// ```dart
/// WeSlider(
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
class WeSlider extends StatelessWidget {
  /// A slider at [value], from [min] to [max].
  const WeSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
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

  /// Where it stands.
  final double value;

  /// Called with each value a drag or a key asks for; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least value.
  final double min;

  /// The most.
  final double max;

  /// How many steps it moves in; any value when null.
  final int? divisions;

  /// The value in words, after the line.
  final String? label;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// What a screen reader says for a value; its share of the whole when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value as it ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its states, to read or to set.
  final WidgetStatesController? statesController;

  /// Its look over [WeThemeData.sliderStyle]: the line as far as the value
  /// ([WeStyle.backgroundColor]), the knob ([WeStyle.iconColor]) and the words.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).sliderStyle];
    final slider = SizedBox(
      height: weKnobRoom,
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
        thumbSize: const Size(weKnobSize, weKnobRoom),
        trackBuilder: (context, details) => WeTrack(
          part: WePart(context, layers, {
            ...details.states,
            if (!details.enabled) WidgetState.disabled,
          }),
          end: details.fraction,
          inset: details.inset,
        ),
        thumbBuilder: (context, details) => weKnob(
          WePart(context, layers, {
            ...details.states,
            ...details.thumbStates,
            if (!details.enabled) WidgetState.disabled,
          }),
        ),
      ),
    );
    final words = label;
    if (words == null) return slider;
    final part = WePart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    return Row(
      children: [
        Expanded(child: slider),
        const SizedBox(width: 12),
        ExcludeSemantics(
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(
              words,
              textAlign: TextAlign.center,
              style: part.text(
                part.type.secondary.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
                part.ink(part.colors.inkMuted),
              ),
            ),
          ),
        ),
      ],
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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// How wide a slider's knob is. Not exported.
const double weKnobSize = 28;

/// How high a slider is, for a finger. Not exported.
const double weKnobRoom = 44;

/// The line of a slider and of a range, green from [start] to [end]. Not
/// exported.
class WeTrack extends StatelessWidget {
  /// A line green from [start] to [end], shares of the whole.
  const WeTrack({
    super.key,
    required this.part,
    this.start = 0,
    required this.end,
    this.inset = 0,
  });

  /// The part it belongs to.
  final WePart part;

  /// Where the green begins and ends, 0 to 1.
  final double start, end;

  /// How far the ends of the line stand from the sides.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final c = part.colors;
    final on = part.look.backgroundColor ?? c.accent;
    return Center(
      child: CustomPaint(
        size: const Size(double.infinity, 2),
        painter: _TrackPainter(
          start: start,
          end: end,
          inset: inset,
          on: part.isDisabled ? on.withValues(alpha: on.a * weOffShare) : on,
          off: c.line,
          fromRight: part.direction == TextDirection.rtl,
        ),
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  const _TrackPainter({
    required this.start,
    required this.end,
    required this.inset,
    required this.on,
    required this.off,
    required this.fromRight,
  });

  final double start, end, inset;
  final Color on, off;
  final bool fromRight;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = size.width - 2 * inset;
    final paint = Paint()..color = off;
    canvas.drawRect(Rect.fromLTWH(inset, 0, whole, size.height), paint);
    final from = inset + whole * (fromRight ? 1 - end : start);
    canvas.drawRect(
      Rect.fromLTWH(from, 0, whole * (end - start), size.height),
      paint..color = on,
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.start != start ||
      old.end != end ||
      old.inset != inset ||
      old.on != on ||
      old.off != off ||
      old.fromRight != fromRight;
}

/// The knob of a slider: white, with a soft edge. Not exported.
Widget weKnob(WePart part) => Center(
  child: WeSurface(
    face: WeFace(
      radius: double.infinity,
      focus: part.isFocused && !part.isDisabled,
    ),
    child: SizedBox.square(
      dimension: weKnobSize,
      child: DecoratedBox(
        decoration: RawBoxDecoration(
          shape: BoxShape.circle,
          color: part.look.iconColor ?? const Color(0xFFFFFFFF),
          boxShadow: [BoxShadow(color: part.colors.line, blurRadius: 3)],
        ),
      ),
    ),
  ),
);
