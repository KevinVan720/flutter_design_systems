import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A slider, to set a value by dragging a handle.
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
  /// A slider with [value].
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

  /// The value.
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; null for none.
  final int? divisions;

  /// The value as a text, after the slider.
  final String? label;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Returns what a screen reader says for a value; a percentage when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value when a drag starts.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [WeThemeData.sliderStyle]. `backgroundColor` is for the
  /// filled part and `iconColor` for the handle.
  ///
  /// Uses only these, and `foregroundColor` and `textStyle` for the [label].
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

/// The width of the handle.
const double weKnobSize = 28;

/// The height of a slider.
const double weKnobRoom = 44;

/// The line of a slider, filled from [start] to [end].
class WeTrack extends StatelessWidget {
  /// A line.
  const WeTrack({
    super.key,
    required this.part,
    this.start = 0,
    required this.end,
    this.inset = 0,
  });

  /// The style and the states of the slider.
  final WePart part;

  /// The start and the end of the filled part, from 0 to 1.
  final double start, end;

  /// The space before and after the line.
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

/// The handle of a slider.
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
