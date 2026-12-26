import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../light/ink.dart';
import '../light/surface.dart';
import '../light/touch.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart' show backlitChosenLamp;
import 'common.dart';

bool _held(Set<WidgetState> states) =>
    states.contains(WidgetState.pressed) ||
    states.contains(WidgetState.dragged);

// Fades [child] out towards the ends of [axis], by [length] at each.
class _Faded extends StatelessWidget {
  const _Faded({required this.length, required this.axis, required this.child});

  final double Function(double whole) length;
  final Axis axis;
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
        colors: const [clear, full, full, clear],
        stops: [0, share, 1 - share, 1],
      ).createShader(rect);
    },
    child: child,
  );
}

/// A number set by drawing a ruler under a line, for a value that is felt more
/// than typed: a weight, a height. The ruler is lit where it is held.
///
/// ```dart
/// BacklitRulerPicker(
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
class BacklitRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max] with [value] under the line.
  const BacklitRulerPicker({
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

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Called as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// Its look over [BacklitThemeData.pickerStyle]: the light while it is held,
  /// the face, the figures and the corner.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).pickerStyle];
    final rest = BacklitPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final figures = rest.theme.textTheme.caption.copyWith(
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
      tickBuilder: (context, tick) => SizedBox(
        height: height,
        child: Column(
          children: [
            const SizedBox(height: 9),
            SizedBox(
              width: 1,
              height: tick.isMajor ? 18 : 9,
              child: ColoredBox(
                color: rest.isDisabled || !tick.isMajor ? c.inkOff : c.inkMuted,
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
              rest.theme.textTheme.title.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              rest.ink(c.ink),
            ),
          ),
          const SizedBox(height: 10),
          _strip(
            BacklitPart(context, layers, {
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

  Widget _strip(BacklitPart part, Widget scale, double height) {
    final c = part.colors;
    final held = _held(part.states) && !part.isDisabled;
    return BacklitTouch(
      child: BacklitSurface(
        states: part.states,
        effects: part.effects,
        face: part.face(
          BacklitFace.opening(
            fill: c.open,
            radius: 18,
            line: part.isFocused ? 1 : 0,
            lamp: held && !part.isPlain
                ? const BacklitLamp(power: 0.7, gap: 11)
                : null,
          ),
        ),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(
                child: _Faded(
                  axis: Axis.horizontal,
                  length: (whole) => math.min(56, whole / 4),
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
                            ? c.knob
                            : part.look.iconColor ?? c.ink,
                        borderRadius: BorderRadius.circular(1),
                      ),
                      child: const SizedBox(width: 2, height: 26),
                    ),
                  ),
                ),
              ),
            ],
          ),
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

/// A number set by turning a knob; the knob is lit while it is held.
///
/// ```dart
/// BacklitDialPicker(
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
class BacklitDialPicker extends StatelessWidget {
  /// A knob from [min] to [max] turned to [value].
  const BacklitDialPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 100,
    this.step = 1,
    this.tickCount = 5,
    this.size = 180,
    this.format,
    this.semanticLabel,
    this.onChangeStart,
    this.onChangeEnd,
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

  /// How many numbers stand round it. A dial under 150 across has none, and
  /// one too small for all of them has the first and the last.
  final int tickCount;

  /// How wide it is.
  final double size;

  /// The words of a number, such as "21.5°".
  final String Function(double value, RawWidgetsLocalizations localizations)?
  format;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// Called as a drag begins.
  final ValueChanged<double>? onChangeStart;

  /// Called as a drag ends.
  final ValueChanged<double>? onChangeEnd;

  /// Its look over [BacklitThemeData.pickerStyle]: the light while it is held,
  /// the face and the figures.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).pickerStyle];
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
      builder: (context, details) => _dial(
        BacklitPart(context, layers, {
          ...details.states,
          if (onChanged == null) WidgetState.disabled,
        }),
        MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        details,
      ),
    );
  }

  Widget _dial(BacklitPart part, TextScaler scaler, RawDialDetails details) {
    final c = part.colors;
    final off = part.isDisabled;
    final held = _held(part.states) && !off;
    final span = details.max - details.min;
    double angleOf(double at) =>
        details.startAngle +
        details.sweepAngle * (span == 0 ? 0 : (at - details.min) / span);
    final ring = size / 2 - 18;
    final title = part.text(
      part.theme.textTheme.title.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      part.ink(c.ink),
    );
    final small = part.theme.textTheme.caption.copyWith(
      color: part.ink(part.colors.inkMuted),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    // Long numbers beside the middle one leave it no room: then the first and
    // the last are enough.
    final ends = {details.ticks.firstOrNull, details.ticks.lastOrNull};
    var beside = 0.0;
    for (final tick in details.ticks) {
      final room =
          _widthOf(tick.label, small, scaler) +
          _widthOf(tick.label, title, scaler) / 2;
      beside = math.max(beside, room);
    }
    final all = beside + 10 <= ring - 13;
    return SizedBox.square(
      dimension: size,
      child: BacklitTouch(
        child: BacklitSurface(
          states: part.states,
          effects: part.effects,
          face: part.face(
            BacklitFace(
              fill: c.panel,
              radius: size / 2,
              gap: 12,
              touch: 0.6,
              line: part.isFocused ? 1 : 0,
              lamp: held && !part.isPlain
                  ? const BacklitLamp(power: 0.4, gap: 12)
                  : null,
              edge: held && part.isPlain ? c.ink : null,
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
                    radius: ring,
                    track: c.open,
                    filling: off
                        ? [c.knob, c.knob]
                        : backlitFilling(c, part.theme.lamps, part.effects),
                    knob: off ? c.knob : part.look.iconColor ?? c.eclipse,
                    rim: c.ink,
                  ),
                ),
              ),
              if (size >= 150)
                for (final tick in details.ticks)
                  if (all || ends.contains(tick))
                    _figure(
                      small,
                      scaler,
                      tick.label,
                      angleOf(tick.value),
                      ring - 13,
                    ),
              Center(child: Text(details.label, style: title)),
            ],
          ),
        ),
      ),
    );
  }

  // A figure inside the ring: its box stands as far out along [angle] as it
  // can with its farthest corner inside [edge].
  static double _widthOf(String words, TextStyle style, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: words, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  Widget _figure(
    TextStyle style,
    TextScaler scaler,
    String label,
    double angle,
    double edge,
  ) => Positioned.fill(
    child: CustomSingleChildLayout(
      delegate: _Inside(angle: angle, edge: edge),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        textScaler: scaler,
        style: style,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0.0))
      ..add(DoubleProperty('max', max, defaultValue: 100.0))
      ..add(DoubleProperty('size', size, defaultValue: 180.0))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

class _Inside extends SingleChildLayoutDelegate {
  const _Inside({required this.angle, required this.edge});

  final double angle, edge;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size child) {
    final x = math.cos(angle), y = math.sin(angle);
    final reach = (x * child.width / 2).abs() + (y * child.height / 2).abs();
    final corner =
        (child.width * child.width + child.height * child.height) / 4;
    final out =
        math.sqrt(math.max(0, reach * reach - corner + edge * edge)) - reach;
    return Offset(
      size.width / 2 + x * out - child.width / 2,
      size.height / 2 + y * out - child.height / 2,
    );
  }

  @override
  bool shouldRelayout(_Inside old) => old.angle != angle || old.edge != edge;
}

class _DialPainter extends CustomPainter {
  const _DialPainter({
    required this.start,
    required this.sweep,
    required this.at,
    required this.radius,
    required this.track,
    required this.filling,
    required this.knob,
    required this.rim,
  });

  final double start, sweep, at, radius;
  final Color track, knob, rim;
  final List<Color> filling;

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.center(Offset.zero);
    final box = Rect.fromCircle(center: middle, radius: radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8;
    final spot = middle + Offset(math.cos(at), math.sin(at)) * radius;
    canvas
      ..drawArc(box, start, sweep, false, line..color = track)
      ..drawArc(
        box,
        start,
        at - start,
        false,
        line..shader = backlitSweep(middle, filling, start, at - start),
      )
      ..drawCircle(spot, 10, Paint()..color = rim)
      ..drawCircle(spot, 8.5, Paint()..color = knob);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.at != at ||
      old.radius != radius ||
      old.track != track ||
      !listEquals(old.filling, filling) ||
      old.knob != knob ||
      old.rim != rim;
}

/// One wheel of a [BacklitWheelPicker]: how many rows it has and their words.
///
/// {@category Inputs}
typedef BacklitWheelColumn = RawPickerColumn;

/// Wheels to turn to a choice, side by side: hours and minutes, a height.
///
/// ```dart
/// BacklitWheelPicker(
///   semanticLabel: 'Remind me after',
///   columns: [
///     BacklitWheelColumn(itemCount: 24, itemLabel: (index) => '$index h'),
///     BacklitWheelColumn(itemCount: 60, itemLabel: (index) => '$index min'),
///   ],
///   selection: selection,
///   onChanged: (next) => setState(() => selection = next),
/// )
/// ```
///
/// {@category Inputs}
class BacklitWheelPicker extends StatelessWidget {
  /// [columns] turned to [selection].
  const BacklitWheelPicker({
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
  final List<BacklitWheelColumn> columns;

  /// The row each wheel is turned to.
  final List<int> selection;

  /// Called with the rows as a wheel comes to rest; null turns them off.
  final ValueChanged<List<int>>? onChanged;

  /// Its name for a screen reader.
  final String? semanticLabel;

  /// How many rows a wheel shows.
  final int visibleItemCount;

  /// Whether the first wheel takes the focus when it opens.
  final bool autofocus;

  /// Its look over [BacklitThemeData.pickerStyle]: the light of the wheel that
  /// is held, the face of the row chosen and the words.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, BacklitTheme.of(context).pickerStyle];
    final rest = BacklitPart(context, layers, {
      if (onChanged == null) WidgetState.disabled,
    });
    final c = rest.colors;
    final row = math.max(
      42.0,
      MediaQuery.textScalerOf(context).scale(15) * 1.4 + 18,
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
            rest.theme.textTheme.body.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            rest.isDisabled || !item.enabled
                ? c.inkOff
                : item.selected
                ? c.ink
                : c.inkMuted,
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => _wheel(
        BacklitPart(context, layers, {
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

  Widget _wheel(BacklitPart part, Widget wheel, double row) {
    final c = part.colors;
    final held = _held(part.states) && !part.isDisabled;
    return Stack(
      alignment: Alignment.center,
      children: [
        BacklitSurface(
          states: part.states,
          effects: part.effects,
          face: part.face(
            BacklitFace(
              fill: c.raised,
              radius: 14,
              gap: 7,
              line: part.isFocused ? 1 : 0,
              lamp: held && !part.isPlain ? backlitChosenLamp : null,
              edge: held && part.isPlain ? c.ink : null,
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
