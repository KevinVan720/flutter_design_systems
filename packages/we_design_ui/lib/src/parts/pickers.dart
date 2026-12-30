import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'slider.dart' show weKnob, weKnobSize;

// Fades [child] out towards the ends of [axis]: at the ends the share [least] of
// it is seen, [length] in from there the share [most], and all of it beyond.
class _Faded extends StatelessWidget {
  const _Faded({
    required this.length,
    required this.axis,
    this.least = 0,
    this.most = 1,
    required this.child,
  });

  final double Function(double whole) length;
  final Axis axis;
  final double least, most;
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) {
      final along = axis == Axis.horizontal;
      final whole = along ? rect.width : rect.height;
      final share = whole <= 0 ? 0.0 : (length(whole) / whole).clamp(0.0, 0.5);
      const full = Color(0xFF000000);
      final edge = full.withValues(alpha: least);
      final near = full.withValues(alpha: most);
      return LinearGradient(
        begin: along ? Alignment.centerLeft : Alignment.topCenter,
        end: along ? Alignment.centerRight : Alignment.bottomCenter,
        colors: [edge, near, full, full, near, edge],
        stops: [0, share, share, 1 - share, 1 - share, 1],
      ).createShader(rect);
    },
    child: child,
  );
}

/// A number set by drawing a ruler under a line, for a value that is felt more
/// than typed: a weight, a height.
///
/// ```dart
/// WeRulerPicker(
///   value: weight,
///   min: 40,
///   max: 140,
///   step: 0.5,
///   semanticLabel: 'Weight',
///   onChanged: (next) => setState(() => weight = next),
/// )
/// ```
///
/// {@category Inputs}
class WeRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max] with [value] under the line.
  const WeRulerPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.majorEvery = 10,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number under the line.
  final double value;

  /// Called with each number the line passes; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least number.
  final double min;

  /// The greatest number.
  final double max;

  /// The number from one mark to the next.
  final double step;

  /// Every how many marks one is long and has its number.
  final int majorEvery;

  /// The words of a number, such as "62.5 kg".
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [WeThemeData.pickerStyle]: the line in the
  /// middle ([WeStyle.iconColor]) and the figures.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).pickerStyle];
    final rest = WePart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final figures = rest.type.caption.copyWith(
      color: rest.ink(c.inkMuted),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final height = 40 + MediaQuery.textScalerOf(context).scale(12) * 1.4;
    return RawRulerPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      majorEvery: majorEvery,
      spacing: 10,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      tickBuilder: (context, tick) => SizedBox(
        height: height,
        child: Column(
          children: [
            const SizedBox(height: 9),
            SizedBox(
              width: 1,
              height: tick.isMajor ? 20 : 10,
              child: ColoredBox(
                color: rest.isDisabled || !tick.isMajor ? c.line : c.inkFaint,
              ),
            ),
            if (tick.isMajor) ...[
              const SizedBox(height: 5),
              OverflowBox(
                maxWidth: double.infinity,
                fit: OverflowBoxFit.deferToChild,
                child: Text(tick.label, style: figures, maxLines: 1),
              ),
            ],
          ],
        ),
      ),
      builder: (context, details, scale) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            details.label,
            style: rest.text(
              rest.type.headline.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              rest.ink(c.ink),
            ),
          ),
          const SizedBox(height: 8),
          _strip(
            WePart(context, layers, {
              ...details.states,
              if (onChanged == null) WidgetState.disabled,
            }),
            scale,
            height,
          ),
        ],
      ),
    );
  }

  Widget _strip(WePart part, Widget scale, double height) {
    final c = part.colors;
    return WeSurface(
      face: part.face(WeFace(radius: part.corners.control), rim: false),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: _Faded(
                axis: Axis.horizontal,
                length: (whole) => math.min(80, whole / 4),
                child: scale,
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: ColoredBox(
                    color: part.isDisabled
                        ? c.inkOff
                        : part.look.iconColor ?? c.accent,
                    child: const SizedBox(width: 2, height: 32),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

/// A number set by turning a knob on a ring, green as far as the value.
///
/// ```dart
/// WeDialPicker(
///   value: warmth,
///   min: 16,
///   max: 28,
///   step: 0.5,
///   semanticLabel: 'Warmth',
///   format: (value, words) => '${value.toStringAsFixed(1)}°',
///   onChanged: (next) => setState(() => warmth = next),
/// )
/// ```
///
/// {@category Inputs}
class WeDialPicker extends StatelessWidget {
  /// A knob from [min] to [max] turned to [value].
  const WeDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 5,
    this.size = 220,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// The number it is turned to.
  final double value;

  /// Called with each number it is turned to; null turns it off.
  final ValueChanged<double>? onChanged;

  /// The least number.
  final double min;

  /// The greatest number.
  final double max;

  /// The number from one stop to the next.
  final double step;

  /// How many small marks stand inside the ring.
  final int tickCount;

  /// How wide it is.
  final double size;

  /// The words of a number, such as "21.5°".
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its look over [WeThemeData.pickerStyle]: the ring as
  /// far as the value ([WeStyle.backgroundColor]), the knob
  /// ([WeStyle.iconColor]) and the figures.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).pickerStyle];
    return RawDialPicker(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      step: step,
      tickCount: tickCount,
      format: format,
      semanticLabel: semanticLabel,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, details) => _dial(
        WePart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        details,
      ),
    );
  }

  Widget _dial(WePart part, TextScaler scaler, RawDialDetails details) {
    final c = part.colors;
    final on = part.look.backgroundColor ?? c.accent;
    final at = details.valueAngle;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DialPainter(
                start: details.startAngle,
                sweep: details.sweepAngle,
                at: at,
                marks: details.ticks.length,
                on: part.isDisabled
                    ? on.withValues(alpha: on.a * weOffShare)
                    : on,
                off: c.line,
                mark: c.inkFaint,
              ),
            ),
          ),
          Align(
            alignment: Alignment(math.cos(at), math.sin(at)),
            child: SizedBox.square(dimension: weKnobSize, child: weKnob(part)),
          ),
          Center(
            child: SizedBox(
              width: size * 0.56,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  details.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  textScaler: scaler,
                  style: part.text(part.type.figure, part.ink(c.ink)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('size', size, defaultValue: 220.0))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// A thin ring, and marks inside it.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.start,
    required this.sweep,
    required this.at,
    required this.marks,
    required this.on,
    required this.off,
    required this.mark,
  });

  final double start, sweep, at;
  final int marks;
  final Color on, off, mark;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    // Through the middle of the knob.
    final radius = size.shortestSide / 2 - weKnobSize / 2;
    final ring = Rect.fromCircle(center: middle, radius: radius);
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = off;
    canvas
      ..drawArc(ring, start, sweep, false, pen)
      ..drawArc(ring, start, at - start, false, pen..color = on);
    pen
      ..strokeWidth = 1
      ..color = mark;
    for (var i = 0; i < marks && marks > 1; i++) {
      final angle = start + sweep * i / (marks - 1);
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        middle + way * (radius - weKnobSize / 2 - 10),
        middle + way * (radius - weKnobSize / 2 - 4),
        pen,
      );
    }
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.at != at ||
      old.marks != marks ||
      old.on != on ||
      old.off != off ||
      old.mark != mark;
}

/// One wheel of a [WeWheelPicker]: how many rows it has and their words.
///
/// {@category Inputs}
typedef WeWheelColumn = RawPickerColumn;

/// Columns to turn to a choice, side by side: hours and minutes, a height. The
/// rows chosen lie on one grey block.
///
/// ```dart
/// WeWheelPicker(
///   semanticLabel: 'Remind me after',
///   columns: [
///     WeWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
///     WeWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
///   ],
///   selection: selection,
///   onChanged: (next) => setState(() => selection = next),
/// )
/// ```
///
/// {@category Inputs}
class WeWheelPicker extends StatelessWidget {
  /// [columns] turned to [selection].
  const WeWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.autofocus = false,
    this.style,
  });

  /// The wheels.
  final List<WeWheelColumn> columns;

  /// The row each wheel is turned to.
  final List<int> selection;

  /// Called with the rows as a wheel comes to rest; null turns them off.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows a wheel shows.
  final int visibleItemCount;

  /// Whether the first wheel takes the focus when it opens.
  final bool autofocus;

  /// Its look over [WeThemeData.pickerStyle]: the ground of the rows chosen,
  /// its corner and the words.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).pickerStyle];
    final rest = WePart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final row = math.max(
      rest.rowHeight,
      MediaQuery.textScalerOf(context).scale(17) * 1.4 + 16,
    );
    return RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: row,
      visibleItemCount: visibleItemCount,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      // Flat rows, as on a list.
      diameterRatio: 100,
      squeeze: 1,
      itemBuilder: (context, item) => Center(
        child: Text(
          item.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: rest.text(
            rest.type.body.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            rest.ink(item.enabled ? c.ink : c.inkMuted),
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => _wheel(
        WePart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        wheel,
        row,
      ),
      layoutBuilder: (context, list) => Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: WeSurface(
              face: rest.face(
                WeFace(fill: c.block, radius: rest.corners.control),
              ),
              child: SizedBox(height: row, width: double.infinity),
            ),
          ),
          Row(children: [for (final wheel in list) Expanded(child: wheel)]),
        ],
      ),
    );
  }

  Widget _wheel(WePart part, Widget wheel, double row) => Stack(
    alignment: Alignment.center,
    children: [
      // The rows are fainter the farther they are from the one chosen.
      _Faded(
        axis: Axis.vertical,
        length: (whole) => math.max(0, (whole - row) / 2),
        least: 0.05,
        most: 0.4,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: wheel,
        ),
      ),
      if (part.isFocused && !part.isDisabled)
        IgnorePointer(
          child: Padding(
            // As far in as the band under it.
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: WeSurface(
              face: WeFace(
                radius: part.corners.control,
                focus: true,
                focusGap: -4,
              ),
              child: SizedBox(height: row, width: double.infinity),
            ),
          ),
        ),
    ],
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IterableProperty<int>('selection', selection))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
