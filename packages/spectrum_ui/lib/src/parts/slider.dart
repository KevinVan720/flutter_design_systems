import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'field.dart';

/// The start and the end of a [SpectrumRangeSlider].
///
/// {@category Inputs}
typedef SpectrumRangeValues = RawRangeValues;

/// A slider to choose a value.
///
/// The arrow keys move it by a step, Page Up and Page Down by a larger one,
/// Home and End to its ends.
///
/// ```dart
/// SpectrumSlider(
///   labelText: 'Volume',
///   valueText: '${(volume * 100).round()}',
///   value: volume,
///   onChanged: (next) => setState(() => volume = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumSlider extends StatelessWidget {
  /// A slider for [value].
  const SpectrumSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.fillFrom,
    this.labelText,
    this.valueText,
    this.size,
    this.emphasized,
    this.isThick = false,
    this.isPrecise = false,
    this.semanticLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.statesController,
    this.style,
  }) : assert(min < max, 'min is not under max');

  /// The value.
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; when null, any value can be chosen.
  final int? divisions;

  /// The value from which it is filled; [min] when null. Use the middle for a
  /// value that goes in both directions.
  final double? fillFrom;

  /// The label.
  final String? labelText;

  /// The value as text, shown beside the label; null for none.
  final String? valueText;

  /// The size of the text and the handle; when null, that of its form, or
  /// medium without one.
  final SpectrumSize? size;

  /// Whether the filled part has the accent colour instead of grey; when null,
  /// as in its form.
  final bool? emphasized;

  /// Whether the line is thick.
  final bool isThick;

  /// Whether the handle is narrow, which hides less of the line.
  final bool isPrecise;

  /// The name for a screen reader; [labelText] when null.
  final String? semanticLabel;

  /// Writes the value for a screen reader, such as "20 degrees"; as a
  /// percentage when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [SpectrumThemeData.sliderStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the filled part,
  /// `backgroundColor`, that of the rest, `iconColor`, that of the handle,
  /// `sideColor`, that of its border, and `mouseCursor`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final look = _Look(
      [style, SpectrumTheme.of(context).sliderStyle],
      own,
      emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
      isThick: isThick,
      isPrecise: isPrecise,
      enabled: onChanged != null,
    );
    final thumb = look.thumbOf(context);
    final from = fillFrom;
    return look.named(
      context,
      labelText,
      valueText,
      RawSlider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        semanticLabel: semanticLabel ?? labelText,
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        mouseCursor: SpectrumPart.cursor(
          look.layers,
          enabled: onChanged != null,
        ),
        thumbSize: thumb,
        trackBuilder: (context, details) => look.track(
          context,
          from: from == null ? 0 : ((from - min) / (max - min)).clamp(0, 1),
          to: details.fraction,
          inset: details.inset,
        ),
        thumbBuilder: (context, details) =>
            look.handle(context, {...details.states, ...details.thumbStates}),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('fillFrom', fillFrom, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('valueText', valueText, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(FlagProperty('isThick', value: isThick, ifTrue: 'isThick'))
      ..add(FlagProperty('isPrecise', value: isPrecise, ifTrue: 'isPrecise'))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A slider with two handles, to choose a range.
///
/// ```dart
/// SpectrumRangeSlider(
///   labelText: 'Price',
///   valueText: '${price.start.round()} to ${price.end.round()}',
///   min: 0,
///   max: 200,
///   values: price,
///   onChanged: (next) => setState(() => price = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumRangeSlider extends StatelessWidget {
  /// A slider for [values].
  const SpectrumRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.labelText,
    this.valueText,
    this.size,
    this.emphasized,
    this.isThick = false,
    this.isPrecise = false,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  }) : assert(min < max, 'min is not under max');

  /// The start and the end of the range.
  final SpectrumRangeValues values;

  /// Called with the new range while it changes; null disables it.
  final ValueChanged<SpectrumRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; when null, any value can be chosen.
  final int? divisions;

  /// The least distance between the start and the end.
  final double minGap;

  /// The label.
  final String? labelText;

  /// The range as text, shown beside the label; null for none.
  final String? valueText;

  /// The size of the text and the handles; when null, that of its form, or
  /// medium without one.
  final SpectrumSize? size;

  /// Whether the filled part has the accent colour instead of grey; when null,
  /// as in its form.
  final bool? emphasized;

  /// Whether the line is thick.
  final bool isThick;

  /// Whether the handles are narrow, which hides less of the line.
  final bool isPrecise;

  /// The name of the first handle for a screen reader; made from [labelText]
  /// when null.
  final String? startLabel;

  /// The name of the second handle for a screen reader; made from [labelText]
  /// when null.
  final String? endLabel;

  /// Writes the value for a screen reader, such as "20 degrees"; as a
  /// percentage when null.
  final String Function(double value)? semanticFormatterCallback;

  /// Called with the range when the user starts to change it.
  final ValueChanged<SpectrumRangeValues>? onChangeStart;

  /// Called with the range when the user is done.
  final ValueChanged<SpectrumRangeValues>? onChangeEnd;

  /// Its style, over [SpectrumThemeData.sliderStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the filled part,
  /// `backgroundColor`, that of the rest, `iconColor`, that of the handles, and
  /// `sideColor`, that of their border.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final own = SpectrumFormScope.sizeOf(context, size);
    final look = _Look(
      [style, SpectrumTheme.of(context).sliderStyle],
      own,
      emphasized: SpectrumFormScope.emphasizedOf(context, emphasized),
      isThick: isThick,
      isPrecise: isPrecise,
      enabled: onChanged != null,
    );
    final name = labelText;
    final words = RawWidgetsLocalizations.of(context);
    return look.named(
      context,
      name,
      valueText,
      RawRangeSlider(
        values: values,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        minGap: minGap,
        startLabel:
            startLabel ??
            (name == null ? null : '$name, ${words.rangeSliderStartLabel}'),
        endLabel:
            endLabel ??
            (name == null ? null : '$name, ${words.rangeSliderEndLabel}'),
        semanticFormatterCallback: semanticFormatterCallback,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        thumbSize: look.thumbOf(context),
        trackBuilder: (context, details) =>
            look.track(context, from: details.start, to: details.end, inset: 0),
        thumbBuilder: (context, _, states) => look.handle(context, states),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        ObjectFlagProperty<ValueChanged<SpectrumRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DoubleProperty('min', min, defaultValue: null))
      ..add(DoubleProperty('max', max, defaultValue: null))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(DoubleProperty('minGap', minGap, defaultValue: null))
      ..add(StringProperty('labelText', labelText, defaultValue: null))
      ..add(StringProperty('valueText', valueText, defaultValue: null))
      ..add(EnumProperty<SpectrumSize>('size', size, defaultValue: null))
      ..add(FlagProperty('isThick', value: isThick, ifTrue: 'isThick'))
      ..add(FlagProperty('isPrecise', value: isPrecise, ifTrue: 'isPrecise'))
      ..add(StringProperty('startLabel', startLabel, defaultValue: null))
      ..add(StringProperty('endLabel', endLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<SpectrumRangeValues>>.has(
          'onChangeStart',
          onChangeStart,
        ),
      )
      ..add(
        ObjectFlagProperty<ValueChanged<SpectrumRangeValues>>.has(
          'onChangeEnd',
          onChangeEnd,
        ),
      )
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// How a slider of one size looks.
class _Look {
  const _Look(
    this.layers,
    this.size, {
    required this.emphasized,
    required this.isThick,
    required this.isPrecise,
    required this.enabled,
  });

  final List<SpectrumStyle?> layers;
  final SpectrumSize size;
  final bool emphasized, isThick, isPrecise, enabled;

  SpectrumPart _part(BuildContext context, Set<WidgetState> states) =>
      SpectrumPart(context, layers, {
        ...states,
        if (!enabled) WidgetState.disabled,
      }, size: size);

  Size thumbOf(BuildContext context) {
    final part = _part(context, const {});
    final round = switch (size) {
      SpectrumSize.xs || SpectrumSize.s => 18.0,
      SpectrumSize.m => 20.0,
      SpectrumSize.l => 22.0,
      SpectrumSize.xl => 24.0,
    };
    return Size(
      part.px(isPrecise ? 6 : round),
      part.px(isPrecise ? round + 2 : round),
    );
  }

  // [slider] under its name and its value. The middle of the handle goes to
  // both ends of the line, so half of it stands out there.
  Widget named(
    BuildContext context,
    String? label,
    String? value,
    Widget slider,
  ) {
    final part = _part(context, const {});
    final over = thumbOf(context).width;
    final ink = part.isDisabled ? part.colors.disabled : part.colors.subdued;
    final words = part.words.copyWith(color: ink);
    final line = LimitedBox(
      maxWidth: part.px(192),
      child: SizedBox(
        height: part.height,
        child: LayoutBuilder(
          builder: (context, room) => OverflowBox(
            minWidth: 0,
            maxWidth: room.maxWidth + over,
            child: slider,
          ),
        ),
      ),
    );
    if (label == null && value == null) return line;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The slider says both.
        ExcludeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 12,
            children: [
              Expanded(child: Text(label ?? '', style: words)),
              if (value != null) Text(value, style: words),
            ],
          ),
        ),
        line,
      ],
    );
  }

  Widget track(
    BuildContext context, {
    required double from,
    required double to,
    required double inset,
  }) {
    final part = _part(context, const {});
    final c = part.colors;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Center(
        child: CustomPaint(
          size: Size(double.infinity, part.px(isThick ? 16 : 4)),
          painter: _Track(
            from: from,
            to: to,
            line: part.isDisabled
                ? c.disabledFill
                : part.look.backgroundColor ?? c.gray[300],
            fill: part.isDisabled
                ? c.disabledFill
                : part.look.foregroundColor ??
                      (emphasized ? c.accent[900] : c.gray[700]),
            radius: isThick ? part.corners.box : double.infinity,
            leftToRight: part.direction == TextDirection.ltr,
          ),
        ),
      ),
    );
  }

  Widget handle(BuildContext context, Set<WidgetState> states) {
    final part = _part(context, states);
    final c = part.colors;
    final held = part.isPressed || states.contains(WidgetState.dragged);
    return Center(
      child: SpectrumSink(
        pressed: held && !part.isDisabled,
        child: SpectrumSurface(
          face: SpectrumFace(
            fill: part.look.iconColor ?? c.gray[25],
            line: part.isDisabled
                ? c.gray[300]
                : part.look.sideColor ??
                      c.gray[held || part.isHovered ? 900 : 800],
            lineWidth: 2,
            radius: double.infinity,
            focus: part.isFocused && !part.isDisabled,
          ),
          child: SizedBox.fromSize(size: thumbOf(context)),
        ),
      ),
    );
  }
}

class _Track extends CustomPainter {
  const _Track({
    required this.from,
    required this.to,
    required this.line,
    required this.fill,
    required this.radius,
    required this.leftToRight,
  });

  final double from, to;
  final Color line, fill;
  final double radius;
  final bool leftToRight;

  @override
  void paint(Canvas canvas, Size size) {
    final round = Radius.circular(math.min(radius, size.height / 2));
    void piece(double from, double to, Color color) {
      final a = size.width * (leftToRight ? from : 1 - from);
      final b = size.width * (leftToRight ? to : 1 - to);
      canvas.drawRRect(
        RRect.fromLTRBR(
          math.min(a, b),
          0,
          math.max(a, b),
          size.height,
          round,
        ).scaleRadii(),
        Paint()..color = color,
      );
    }

    piece(0, 1, line);
    if (from != to) piece(from, to, fill);
  }

  @override
  bool shouldRepaint(_Track old) =>
      old.from != from ||
      old.to != to ||
      old.line != line ||
      old.fill != fill ||
      old.radius != radius ||
      old.leftToRight != leftToRight;
}
