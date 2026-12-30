import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'tooltip.dart';

/// The start and the end of an [AntRangeSlider].
///
/// {@category Inputs}
typedef AntRangeValues = RawRangeValues;

/// A label below a value of an [AntSlider].
///
/// {@category Inputs}
@immutable
class AntSliderMark {
  /// A mark with [label] below [value].
  const AntSliderMark(this.value, this.label);

  /// The value.
  final double value;

  /// The label.
  final String label;
}

/// A control to select a value by dragging a handle along a line.
///
/// The arrow keys, Page Up, Page Down, Home and End change it too.
///
/// ```dart
/// AntSlider(
///   semanticLabel: 'Volume',
///   value: volume,
///   onChanged: (next) => setState(() => volume = next),
/// )
/// ```
///
/// {@category Inputs}
class AntSlider extends StatelessWidget {
  /// A slider for [value].
  const AntSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.marks = const [],
    this.showTicks = false,
    this.fillFrom,
    this.tooltip,
    this.showTooltip = true,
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

  /// Labels below some of the values, each with a dot on the line.
  final List<AntSliderMark> marks;

  /// Whether there is a dot on the line for each of the [divisions].
  final bool showTicks;

  /// The value from which it is filled; [min] when null. Use the middle for a
  /// value that goes in both directions.
  final double? fillFrom;

  /// Returns the text above the handle for a value; the number when null.
  final String Function(double value)? tooltip;

  /// Whether the value is shown above a handle under the pointer or while it is
  /// dragged; never on a phone.
  final bool showTooltip;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Returns what a screen reader says for a value; when null, the text above
  /// the handle.
  final String Function(double value)? semanticFormatterCallback;

  /// Called when a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The states it shows; null creates a controller.
  final WidgetStatesController? statesController;

  /// Its style, over [AntThemeData.sliderStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the filled part,
  /// `backgroundColor`, that of the rest, `iconColor`, that of the handle,
  /// `sideColor`, that of its border, and `mouseCursor`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = _Look(
      [style, AntTheme.of(context).sliderStyle],
      min: min,
      max: max,
      enabled: onChanged != null,
      marks: marks,
      ticks: showTicks ? divisions : null,
    );
    final from = fillFrom;
    final said = _words(context, tooltip, max - min, divisions);
    return look.box(
      context,
      RawSlider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        semanticLabel: semanticLabel,
        semanticFormatterCallback: semanticFormatterCallback ?? said,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: statesController,
        mouseCursor: AntPart.cursor(look.layers, enabled: onChanged != null),
        thumbSize: look.thumbOf(context),
        trackBuilder: (context, details) => look.track(
          context,
          details.states,
          from: from == null ? 0 : look.share(from),
          to: details.fraction,
        ),
        thumbBuilder: (context, details) =>
            look.handle(context, details.states, over: details.thumbHovered),
        valueIndicatorBuilder: !showTooltip || AntTheme.of(context).isMobile
            ? null
            : (context, details) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: antBubble(context, Text(said(details.value))),
              ),
      ),
      low: math.min(value, fillFrom ?? min),
      high: math.max(value, fillFrom ?? min),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

/// A slider with two handles, to choose a range.
///
/// ```dart
/// AntRangeSlider(
///   max: 200,
///   values: price,
///   onChanged: (next) => setState(() => price = next),
/// )
/// ```
///
/// {@category Inputs}
class AntRangeSlider extends StatelessWidget {
  /// A slider for [values].
  const AntRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.divisions,
    this.minGap = 0,
    this.marks = const [],
    this.showTicks = false,
    this.tooltip,
    this.showTooltip = true,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.onChangeStart,
    this.onChangeEnd,
    this.style,
  }) : assert(min < max, 'min is not under max');

  /// The start and the end of the range.
  final AntRangeValues values;

  /// Called with the new range while it changes; null disables it.
  final ValueChanged<AntRangeValues>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// The number of steps; when null, any value can be chosen.
  final int? divisions;

  /// The smallest distance between the start and the end.
  final double minGap;

  /// Labels below some of the values, each with a dot on the line.
  final List<AntSliderMark> marks;

  /// Whether there is a dot on the line for each of the [divisions].
  final bool showTicks;

  /// Returns the text above the handle for a value; the number when null.
  final String Function(double value)? tooltip;

  /// Whether the value is shown above a handle under the pointer or while it is
  /// dragged; never on a phone.
  final bool showTooltip;

  /// The name of the first handle for a screen reader; "Range start" in the
  /// app's language when null.
  final String? startLabel;

  /// The name of the second handle for a screen reader; "Range end" in the
  /// app's language when null.
  final String? endLabel;

  /// Returns what a screen reader says for a value; when null, the text above
  /// the handle.
  final String Function(double value)? semanticFormatterCallback;

  /// Called when a drag begins.
  final ValueChanged<AntRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<AntRangeValues>? onChangeEnd;

  /// Its style, over [AntThemeData.sliderStyle].
  ///
  /// Uses only `foregroundColor`, the colour of the filled part,
  /// `backgroundColor`, that of the rest, `iconColor`, that of the handles, and
  /// `sideColor`, that of their border.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final look = _Look(
      [style, AntTheme.of(context).sliderStyle],
      min: min,
      max: max,
      enabled: onChanged != null,
      marks: marks,
      ticks: showTicks ? divisions : null,
    );
    final words = RawWidgetsLocalizations.of(context);
    final said = _words(context, tooltip, max - min, divisions);
    final bubbles = showTooltip && !AntTheme.of(context).isMobile;
    return look.box(
      context,
      _Watched(
        builder: (context, over) => RawRangeSlider(
          values: values,
          onChanged: onChanged,
          min: min,
          max: max,
          divisions: divisions,
          minGap: minGap,
          startLabel: startLabel ?? words.rangeSliderStartLabel,
          endLabel: endLabel ?? words.rangeSliderEndLabel,
          semanticFormatterCallback: semanticFormatterCallback ?? said,
          onChangeStart: onChangeStart,
          onChangeEnd: onChangeEnd,
          thumbSize: look.thumbOf(context),
          mouseCursor: AntPart.cursor(look.layers, enabled: onChanged != null),
          trackBuilder: (context, details) => look.track(
            context,
            {if (over) WidgetState.hovered},
            from: details.start,
            to: details.end,
            inset: 0,
          ),
          thumbBuilder: (context, thumb, states) {
            final handle = look.handle(context, {
              ...states,
              if (over) WidgetState.hovered,
            }, over: states.contains(WidgetState.hovered));
            return !bubbles
                ? handle
                : AntTooltip(
                    wait: Duration.zero,
                    message: said(thumb == 0 ? values.start : values.end),
                    child: handle,
                  );
          },
        ),
      ),
      low: values.start,
      high: values.end,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AntRangeValues>('values', values))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max))
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(
        ObjectFlagProperty<ValueChanged<AntRangeValues>>.has(
          'onChanged',
          onChanged,
        ),
      )
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

// The words of a value: whole numbers on a long line, a digit or two after the
// point on a short one.
String Function(double value) _words(
  BuildContext context,
  String Function(double value)? own,
  double span,
  int? divisions,
) {
  final words = RawWidgetsLocalizations.of(context);
  final step = divisions == null ? span / 100 : span / divisions;
  final digits = step >= 1 && step == step.roundToDouble()
      ? 0
      : math.max(0, math.min(3, (-math.log(step) / math.ln10).ceil()));
  return own ??
      (value) =>
          words.formatDecimal(double.parse(value.toStringAsFixed(digits)));
}

class _Watched extends StatefulWidget {
  const _Watched({required this.builder});

  final Widget Function(BuildContext context, bool over) builder;

  @override
  State<_Watched> createState() => _WatchedState();
}

class _WatchedState extends State<_Watched> {
  bool _over = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _over = true),
    onExit: (_) => setState(() => _over = false),
    child: widget.builder(context, _over),
  );
}

// How a slider looks.
class _Look {
  const _Look(
    this.layers, {
    required this.min,
    required this.max,
    required this.enabled,
    required this.marks,
    required this.ticks,
  });

  final List<AntStyle?> layers;
  final double min, max;
  final bool enabled;
  final List<AntSliderMark> marks;
  final int? ticks;

  double share(double value) => ((value - min) / (max - min)).clamp(0, 1);

  AntPart _part(BuildContext context, Set<WidgetState> states) =>
      AntPart(context, layers, {...states, if (!enabled) WidgetState.disabled});

  Size thumbOf(BuildContext context) =>
      Size.square(AntTheme.of(context).isMobile ? 28 : 10);

  // [slider] in its height, over the words of its marks, darker between
  // [low] and [high].
  Widget box(
    BuildContext context,
    Widget slider, {
    required double low,
    required double high,
  }) {
    final part = _part(context, const {});
    final phone = part.isMobile;
    final line = LimitedBox(
      maxWidth: 200,
      child: SizedBox(
        height: phone ? 32 : part.metrics.controlHeight + 2,
        child: slider,
      ),
    );
    if (marks.isEmpty) return line;
    final style = phone
        ? part.type.small.copyWith(fontSize: 11, height: 1)
        : part.type.base;
    final edge = thumbOf(context).width / 2;
    final ltr = part.direction == TextDirection.ltr;
    final tall =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        line,
        // The slider says its value; these are for the eye.
        ExcludeSemantics(
          child: Transform.translate(
            offset: Offset(0, phone ? 0 : -11),
            child: SizedBox(
              height: tall,
              child: LayoutBuilder(
                builder: (context, room) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final AntSliderMark(:value, label: words) in marks)
                      PositionedDirectional(
                        start: edge + (room.maxWidth - 2 * edge) * share(value),
                        child: FractionalTranslation(
                          translation: Offset(ltr ? -0.5 : 0.5, 0),
                          child: Text(
                            words,
                            maxLines: 1,
                            style: style.copyWith(
                              color: part.isDisabled
                                  ? part.colors.textQuaternary
                                  : phone || value >= low && value <= high
                                  ? part.colors.text
                                  : part.colors.textTertiary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget track(
    BuildContext context,
    Set<WidgetState> states, {
    required double from,
    required double to,
    double? inset,
  }) {
    final part = _part(context, states);
    final c = part.colors;
    final phone = part.isMobile;
    final off = part.isDisabled;
    final active = !off && (part.isHovered || part.isPressed);
    final fill =
        part.look.foregroundColor ??
        (phone
            ? off
                  ? Color.lerp(c.primary.base, c.container, 0.6)!
                  : c.primary.base
            : off
            ? c.fillTertiary
            : active
            ? c.primary.borderHover
            : c.primary.border);
    final rail =
        part.look.backgroundColor ??
        (phone || !active ? c.fillTertiary : c.fillSecondary);
    final count = ticks;
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: inset ?? thumbOf(context).width / 2,
      ),
      child: TweenAnimationBuilder<Color?>(
        duration: phone || rawReduceMotionOf(context) ? Duration.zero : antMid,
        tween: ColorTween(end: fill),
        builder: (context, tone, _) => CustomPaint(
          size: Size.infinite,
          painter: _Track(
            from: from,
            to: to,
            rail: rail,
            fill: tone ?? fill,
            height: phone ? 3 : 4,
            round: phone ? 1.5 : 2,
            leftToRight: part.direction == TextDirection.ltr,
            marks: [
              if (count != null)
                for (var i = 0; i <= count; i++) i / count,
              for (final mark in marks) share(mark.value),
            ],
            // A computer's marks are rings on the page's own colour.
            ground: phone ? null : c.elevated,
            markLine: phone
                ? rail
                : Color.alphaBlend(c.fillSecondary, c.elevated),
          ),
        ),
      ),
    );
  }

  Widget handle(
    BuildContext context,
    Set<WidgetState> states, {
    required bool over,
  }) {
    final part = _part(context, states);
    final c = part.colors;
    final off = part.isDisabled;
    final held =
        !off && (part.isPressed || states.contains(WidgetState.dragged));
    if (part.isMobile) {
      final sign = part.look.sideColor ?? c.primary.base;
      return CustomPaint(
        size: const Size.square(28),
        painter: _Grip(
          fill: part.look.iconColor ?? const Color(0xFFFFFFFF),
          sign: off ? sign.withValues(alpha: 0.4) : sign,
          shadow: Color.fromRGBO(0, 0, 0, off ? 0.06 : 0.12),
          ring: part.isFocused && !off ? c.primary.border : null,
        ),
      );
    }
    final active = !off && (held || over || part.isFocused);
    final Color line;
    if (off) {
      line = Color.alphaBlend(c.textQuaternary, c.container);
    } else if (active) {
      line = c.primary.base;
    } else {
      line = part.isHovered ? c.primary.borderHover : c.primary.border;
    }
    return TweenAnimationBuilder<double>(
      duration: rawReduceMotionOf(context) ? Duration.zero : antMid,
      tween: Tween(end: active ? 1 : 0),
      builder: (context, t, _) => TweenAnimationBuilder<Color?>(
        duration: rawReduceMotionOf(context) ? Duration.zero : antMid,
        tween: ColorTween(end: part.look.sideColor ?? line),
        builder: (context, line, _) => CustomPaint(
          size: const Size.square(10),
          painter: _Handle(
            fill: part.look.iconColor ?? c.elevated,
            line: line!,
            halo: c.primary.base.withValues(alpha: 0.2 * t),
            grown: t,
          ),
        ),
      ),
    );
  }
}

class _Track extends CustomPainter {
  const _Track({
    required this.from,
    required this.to,
    required this.rail,
    required this.fill,
    required this.height,
    required this.round,
    required this.leftToRight,
    required this.marks,
    required this.ground,
    required this.markLine,
  });

  final double from, to, height, round;
  final Color rail, fill, markLine;
  final Color? ground;
  final bool leftToRight;
  final List<double> marks;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    double at(double share) => size.width * (leftToRight ? share : 1 - share);
    void piece(double from, double to, Color color) => canvas.drawRRect(
      RRect.fromLTRBR(
        math.min(at(from), at(to)),
        middle - height / 2,
        math.max(at(from), at(to)),
        middle + height / 2,
        Radius.circular(round),
      ).scaleRadii(),
      Paint()..color = color,
    );
    piece(0, 1, rail);
    if (from != to) piece(from, to, fill);
    final low = math.min(from, to), high = math.max(from, to);
    for (final mark in marks) {
      final on = mark >= low && mark <= high;
      final center = Offset(at(mark), middle);
      final inside = ground;
      if (inside == null) {
        canvas.drawCircle(center, 3.5, Paint()..color = on ? fill : markLine);
      } else {
        canvas
          ..drawCircle(center, 4, Paint()..color = on ? fill : markLine)
          ..drawCircle(center, 2, Paint()..color = inside);
      }
    }
  }

  @override
  bool shouldRepaint(_Track old) =>
      old.from != from ||
      old.to != to ||
      old.rail != rail ||
      old.fill != fill ||
      old.height != height ||
      old.leftToRight != leftToRight ||
      old.ground != ground ||
      old.markLine != markLine ||
      !listEquals(old.marks, marks);
}

// A disc with a ring round it, larger and with a pale band while it is used.
class _Handle extends CustomPainter {
  const _Handle({
    required this.fill,
    required this.line,
    required this.halo,
    required this.grown,
  });

  final Color fill, line, halo;
  final double grown;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final radius = 5 + grown;
    final ring = 2 + grown / 2;
    if (halo.a > 0) {
      canvas.drawCircle(middle, radius + 6 * grown, Paint()..color = halo);
    }
    canvas
      ..drawCircle(middle, radius + ring, Paint()..color = line)
      ..drawCircle(middle, radius, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_Handle old) =>
      old.fill != fill ||
      old.line != line ||
      old.halo != halo ||
      old.grown != grown;
}

// The phone's white disc with three short lines on it.
class _Grip extends CustomPainter {
  const _Grip({
    required this.fill,
    required this.sign,
    required this.shadow,
    required this.ring,
  });

  final Color fill, sign, shadow;
  final Color? ring;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    canvas
      ..drawCircle(
        middle + const Offset(0, 2),
        14,
        Paint()
          ..color = shadow
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      )
      ..drawCircle(middle, 14, Paint()..color = fill);
    final focus = ring;
    if (focus != null) {
      canvas.drawCircle(
        middle,
        16.5,
        Paint()
          ..color = focus
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    final paint = Paint()..color = sign;
    void bar(double x, double height) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: middle + Offset(x, 0),
          width: 2,
          height: height,
        ),
        const Radius.circular(1),
      ),
      paint,
    );
    bar(-5, 8);
    bar(0, 12);
    bar(5, 8);
  }

  @override
  bool shouldRepaint(_Grip old) =>
      old.fill != fill ||
      old.sign != sign ||
      old.shadow != shadow ||
      old.ring != ring;
}
