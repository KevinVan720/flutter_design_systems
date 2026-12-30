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

// Fades [child] out towards the ends of [axis], by [length] at each, of which
// the share [empty] shows nothing.
class _Faded extends StatelessWidget {
  const _Faded({
    required this.length,
    required this.axis,
    this.empty = 0,
    required this.child,
  });

  final double Function(double whole) length;
  final Axis axis;
  final double empty;
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) {
      final along = axis == Axis.horizontal;
      final whole = along ? rect.width : rect.height;
      final share = whole <= 0 ? 0.0 : (length(whole) / whole).clamp(0.0, 0.5);
      const full = Color(0xFF000000);
      const clear = Color(0x00000000);
      return LinearGradient(
        begin: along ? Alignment.centerLeft : Alignment.topCenter,
        end: along ? Alignment.centerRight : Alignment.bottomCenter,
        colors: const [clear, clear, full, full, clear, clear],
        stops: [0, share * empty, share, 1 - share, 1 - share * empty, 1],
      ).createShader(rect);
    },
    child: child,
  );
}

/// Sets a value by moving a ruler under a mark, such as a weight.
///
/// When people need an exact number, use a [SpectrumNumberField].
///
/// ```dart
/// SpectrumRulerPicker(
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
class SpectrumRulerPicker extends StatelessWidget {
  /// A ruler at [value].
  const SpectrumRulerPicker({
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

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How much one step changes the value.
  final double step;

  /// How many steps are between two numbers on the ruler.
  final int majorEvery;

  /// Writes a value, such as "62.5 kg", also for a screen reader; the number
  /// when null.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.valuePickerStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `borderRadius`,
  /// `shadows`, `foregroundColor`, `textStyle`, for the value, and `iconColor`,
  /// for the mark.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).valuePickerStyle];
    final rest = SpectrumPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final figures = rest.type.ui.xs.copyWith(
      color: rest.ink(c.subdued),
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
                color: rest.isDisabled || !tick.isMajor
                    ? c.gray[400]
                    : c.subdued,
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
              rest.type.title.l.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              rest.ink(c.body),
            ),
          ),
          const SizedBox(height: 10),
          _strip(
            SpectrumPart(context, layers, {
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

  Widget _strip(SpectrumPart part, Widget scale, double height) {
    final c = part.colors;
    return SpectrumSurface(
      face: part.face(
        SpectrumFace(
          fill: c.gray[100].withValues(alpha: 0),
          radius: part.corners.control,
          focus: part.isFocused,
        ),
      ),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: _Faded(
                axis: Axis.horizontal,
                length: (whole) => math.min(80, whole / 4),
                // No figure is seen cut in two at the ends.
                empty: 0.3,
                child: scale,
              ),
            ),
            Align(
              alignment: Alignment.topCenter,
              child: IgnorePointer(
                child: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: part.isDisabled
                          ? c.detail
                          : part.look.iconColor ?? c.accent[900],
                      borderRadius: BorderRadius.circular(1),
                    ),
                    child: const SizedBox(width: 3, height: 32),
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

/// A round slider with its value in the middle, such as for a temperature.
///
/// When people need an exact number, use a [SpectrumNumberField].
///
/// ```dart
/// SpectrumDialPicker(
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
class SpectrumDialPicker extends StatelessWidget {
  /// A round slider at [value].
  const SpectrumDialPicker({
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

  /// The value, between [min] and [max].
  final double value;

  /// Called with the new value while it changes; null disables it.
  final ValueChanged<double>? onChanged;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// How much one step changes the value.
  final double step;

  /// How many long lines are around it.
  final int tickCount;

  /// The width and height.
  final double size;

  /// Writes a value, such as "21.5°", also for a screen reader; the number when
  /// null.
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Called with the value when the user starts to change it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when the user is done.
  final ValueChanged<double>? onChangeEnd;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.valuePickerStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor`, `side`, `borderRadius`,
  /// `shadows`, `foregroundColor`, `textStyle`, and `iconColor`, for the
  /// handle.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).valuePickerStyle];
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
        SpectrumPart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        details,
      ),
    );
  }

  Widget _dial(SpectrumPart part, TextScaler scaler, RawDialDetails details) {
    final c = part.colors;
    final off = part.isDisabled;
    return SizedBox.square(
      dimension: size,
      child: SpectrumSurface(
        face: part.face(
          SpectrumFace(
            fill: c.gray[100].withValues(alpha: 0),
            radius: double.infinity,
            focus: part.isFocused,
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DialPainter(
                  start: details.startAngle,
                  sweep: details.sweepAngle,
                  at: details.valueAngle,
                  marks: details.ticks.length,
                  rest: c.gray[300],
                  value: off ? c.detail : c.body,
                  knob: off
                      ? c.gray[400]
                      : part.look.iconColor ?? c.accent[900],
                ),
              ),
            ),
            Center(
              child: SizedBox(
                width: size * 0.46,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    details.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    textScaler: scaler,
                    style: part.text(
                      part.type.title.l.copyWith(
                        fontSize: size * 0.16,
                        height: 1.2,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      part.ink(c.body),
                    ),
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
      ..add(DoubleProperty('size', size, defaultValue: 220.0))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

// Strokes round the edge, dark as far as the value, and the hand: a disc
// inside them.
class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.start,
    required this.sweep,
    required this.at,
    required this.marks,
    required this.rest,
    required this.value,
    required this.knob,
  });

  final double start, sweep, at;

  // How many of the strokes are long.
  final int marks;
  final Color rest, value, knob;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final k = size.shortestSide / 320;
    final edge = size.shortestSide / 2 - 2;
    final parts = math.max(1, marks - 1);
    final share = sweep.abs() / (2 * math.pi) * 60 / parts;
    final each = math.max(1, share.round());
    final count = each * parts;
    final pen = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = math.max(1.5, 2 * k);
    final reached = sweep == 0 ? 0 : (at - start) / sweep * count;
    for (var i = 0; i <= count; i++) {
      final angle = start + sweep * i / count;
      final way = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        middle + way * (edge - (i % each == 0 ? 16 : 7) * math.max(k, 0.7)),
        middle + way * edge,
        pen..color = i <= reached + 0.01 ? value : rest,
      );
    }
    canvas.drawCircle(
      middle + Offset(math.cos(at), math.sin(at)) * (edge * 0.71),
      math.max(9, 15.5 * k),
      Paint()..color = knob,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.at != at ||
      old.marks != marks ||
      old.rest != rest ||
      old.value != value ||
      old.knob != knob;
}

/// A column of a [SpectrumWheelPicker], with the number of its rows and their
/// labels.
///
/// {@category Inputs}
typedef SpectrumWheelColumn = RawPickerColumn;

/// Columns that turn like a wheel, to select one value in each, such as hours
/// and minutes.
///
/// In a form a [SpectrumPicker] or a text field is quicker.
///
/// ```dart
/// SpectrumWheelPicker(
///   semanticLabel: 'Remind me after',
///   columns: [
///     SpectrumWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
///     SpectrumWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
///   ],
///   selection: selection,
///   onChanged: (next) => setState(() => selection = next),
/// )
/// ```
///
/// {@category Inputs}
class SpectrumWheelPicker extends StatelessWidget {
  /// A picker with [columns].
  const SpectrumWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.autofocus = false,
    this.style,
  });

  /// The columns.
  final List<SpectrumWheelColumn> columns;

  /// The index of the selected row in each column.
  final List<int> selection;

  /// Called with the new selection when a column stops; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many rows are visible.
  final int visibleItemCount;

  /// Whether the first column takes the focus when it first appears.
  final bool autofocus;

  /// Its style, over [SpectrumThemeData.valuePickerStyle].
  ///
  /// Uses only `textStyle`, and `backgroundColor`, `sideColor`, `side`,
  /// `borderRadius` and `shadows`, for the selected row.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, SpectrumTheme.of(context).valuePickerStyle];
    final rest = SpectrumPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final row = math.max(
      rest.px(32),
      MediaQuery.textScalerOf(context).scale(rest.type.body.s.fontSize!) * 1.4 +
          12,
    );
    return RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: row,
      visibleItemCount: visibleItemCount,
      autofocus: autofocus,
      semanticLabel: semanticLabel,
      itemBuilder: (context, item) => Center(
        child: Text(
          item.label,
          maxLines: 1,
          style: rest.text(
            rest.type.body.s.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            rest.isDisabled || !item.enabled
                ? c.disabled
                : item.selected
                ? c.body
                : c.subdued,
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => _wheel(
        SpectrumPart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        wheel,
        row,
      ),
      layoutBuilder: (context, list) => Row(
        spacing: 6,
        children: [for (final wheel in list) Expanded(child: wheel)],
      ),
    );
  }

  Widget _wheel(SpectrumPart part, Widget wheel, double row) {
    final c = part.colors;
    return Stack(
      alignment: Alignment.center,
      children: [
        SpectrumSurface(
          face: part.face(
            SpectrumFace(
              fill: c.gray[100],
              radius: part.corners.control,
              focus: part.isFocused,
            ),
          ),
          child: SizedBox(height: row, width: double.infinity),
        ),
        // The rows go away towards the wheel's top and bottom.
        _Faded(
          axis: Axis.vertical,
          length: (whole) => math.max(0, (whole - row) / 2 - row * 0.3),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: wheel,
          ),
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('columns', columns.length))
      ..add(IterableProperty<int>('selection', selection))
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}
