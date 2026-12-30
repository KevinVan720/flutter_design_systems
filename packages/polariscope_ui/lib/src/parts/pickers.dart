import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../material/moulding.dart';
import '../material/surface.dart';
import '../theme/bands.dart';
import '../theme/theme.dart';
import '../theme/style.dart';
import 'common.dart';
import 'kit.dart';

/// A ruler to drag, for choosing a number such as a weight.
///
/// The arrow keys move it by [step], Page Up and Page Down by [majorEvery]
/// steps.
///
/// {@category Inputs}
class PolariscopeRulerPicker extends StatelessWidget {
  /// A ruler from [min] to [max], at [value].
  const PolariscopeRulerPicker({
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

  /// Its style, over [PolariscopeThemeData.rulerPickerStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `sideColor`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the pointer.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).rulerPickerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final scaler = MediaQuery.textScalerOf(context);
    final caption = theme.textTheme.caption.copyWith(
      color: enabled ? c.inkSoft : c.annealedInk,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final strip = 30 + scaler.scale(12) * 1.4 + 8;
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
        height: strip,
        child: Column(
          children: [
            const Gap(8),
            Container(
              width: tick.isMajor ? 1.5 : 1,
              height: tick.isMajor ? 18 : 9,
              color: enabled
                  ? (tick.isMajor ? c.inkSoft : c.rule)
                  : c.annealedInk,
            ),
            if (tick.isMajor) ...[
              const Gap(4),
              OverflowBox(
                maxWidth: double.infinity,
                fit: OverflowBoxFit.deferToChild,
                child: Text(tick.label, style: caption, maxLines: 1),
              ),
            ],
          ],
        ),
      ),
      builder: (context, details, scale) {
        final pressed =
            details.states.contains(WidgetState.pressed) ||
            details.states.contains(WidgetState.dragged);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              details.label,
              style: theme.textTheme.title.copyWith(
                color: enabled ? c.ink : c.annealedInk,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const Gap(8),
            SizedBox(
              height: strip,
              child: Moulding(
                kind: PolariscopeRulerPicker,
                mould: Mould(
                  ground: enabled ? groundOf(context) : c.annealed,
                  radius: cornerOf(theme, 14),
                  annealed: !enabled,
                ),
                // Wherever the finger holds the strip, the plastic takes
                // the load: a drag pulls the stress along with it.
                pressed: pressed ? null : false,
                focused: focusedIn(details.states),
                enabled: enabled,
                child: Padding(
                  // The marks keep to the strip's straight run, clear of
                  // its rounded ends.
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Stack(
                    children: [
                      // The marks fade out towards the ends instead of
                      // stopping at a hard edge; the plastic's bands run on
                      // behind them.
                      Positioned.fill(
                        child: _Faded(
                          stops: (width) => [
                            0,
                            14 / width,
                            48 / width,
                            1 - 48 / width,
                            1 - 14 / width,
                            1,
                          ],
                          child: scale,
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _PointerPainter(
                              color: enabled ? c.key : c.annealedInk,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// [child], fading out at both ends of its [axis]. [stops] are the places where
/// it starts and ends, as fractions of its length.
class _Faded extends StatelessWidget {
  const _Faded({
    required this.stops,
    required this.child,
    this.axis = Axis.horizontal,
  });

  final List<double> Function(double length) stops;
  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (rect) {
      const full = Color(0xFF000000);
      const clear = Color(0x00000000);
      final along = axis == Axis.horizontal;
      return LinearGradient(
        begin: along ? Alignment.centerLeft : Alignment.topCenter,
        end: along ? Alignment.centerRight : Alignment.bottomCenter,
        colors: const [clear, clear, full, full, clear, clear],
        stops: [
          for (final s in stops(along ? rect.width : rect.height))
            s.clamp(0.0, 1.0),
        ],
      ).createShader(rect);
    },
    child: child,
  );
}

class _PointerPainter extends CustomPainter {
  _PointerPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final p = Paint()..color = color;
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - 1.5, 4, 3, 26),
          const Radius.circular(1.5),
        ),
        p,
      )
      ..drawPath(
        Path()
          ..moveTo(x - 6, 2)
          ..lineTo(x + 6, 2)
          ..lineTo(x, 9)
          ..close(),
        p,
      );
  }

  @override
  bool shouldRepaint(_PointerPainter old) => old.color != color;
}

/// A dial to turn, for choosing a number such as a temperature.
///
/// The arrow keys move it by [step].
///
/// {@category Inputs}
class PolariscopeDialPicker extends StatelessWidget {
  static const _tickScale = 1.3;

  /// A dial from [min] to [max], at [value].
  const PolariscopeDialPicker({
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

  /// How many numbers are around the dial, with both ends. A [size] below 150
  /// shows none.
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

  /// Its style, over [PolariscopeThemeData.dialPickerStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `textStyle` and `sideColor`,
  /// and [PolariscopeBands] and [PolariscopeEffects].
  ///
  /// `backgroundColor` is the colour of the handle and of the filled part.
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).dialPickerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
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
      builder: (context, details) {
        final pressed =
            details.states.contains(WidgetState.pressed) ||
            details.states.contains(WidgetState.dragged);
        final r = size / 2;
        final band = size * 0.15;
        // A small dial keeps its middle for the value alone.
        final ticks = size < 150 ? const <RawScaleTick>[] : details.ticks;
        // The figures grow with the text, up to what the dial's face holds: the
        // value in the middle and the semantics carry the full size.
        final scaler = MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: _tickScale);
        final span = details.max - details.min;
        double angleOf(double v) =>
            details.startAngle +
            details.sweepAngle * (span == 0 ? 0 : (v - details.min) / span);
        // The bezel: a ring of plastic the marks are printed round. Its
        // moulding holds the whole dial, the figures and the value too: a
        // press or a drag anywhere on it loads the bezel, and the load
        // follows the pointer.
        return SizedBox.square(
          dimension: size,
          child: Moulding(
            kind: PolariscopeDialPicker,
            mould: Mould(
              ground: enabled ? groundOf(context) : c.annealed,
              shape: MouldShape.ring,
              ringInner: r - band,
              annealed: !enabled,
            ),
            pressed: pressed ? null : false,
            focused: focusedIn(details.states),
            enabled: enabled,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _DialPainter(
                      start: details.startAngle,
                      sweep: details.sweepAngle,
                      at: details.valueAngle,
                      radius: r - band / 2,
                      width: 4,
                      groove: enabled
                          ? (c.isLight
                                ? c.inkSoft.withValues(alpha: 0.7)
                                : c.rule)
                          : c.annealed,
                      fill: enabled ? c.key : c.annealedInk,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: CustomMultiChildLayout(
                    delegate: _DialWords(
                      angles: [for (final tick in ticks) angleOf(tick.value)],
                      edge: r - band - scaler.scale(4),
                    ),
                    children: [
                      for (final (i, tick) in ticks.indexed)
                        LayoutId(
                          id: i,
                          child: Text(
                            tick.label,
                            maxLines: 1,
                            softWrap: false,
                            textScaler: scaler,
                            style: theme.textTheme.caption.copyWith(
                              color: enabled ? c.inkSoft : c.annealedInk,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      LayoutId(
                        id: _DialWords.value,
                        child: Text(
                          details.label,
                          style: theme.textTheme.title.copyWith(
                            color: enabled ? c.ink : c.annealedInk,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// The figures printed inside a dial's bezel and its value among them.
class _DialWords extends MultiChildLayoutDelegate {
  _DialWords({required this.angles, required this.edge});

  static const Object value = 'value';

  final List<double> angles;
  final double edge;

  @override
  void performLayout(Size size) {
    final middle = size.height / 2;
    var over = 0.0, under = size.height;
    for (final (i, angle) in angles.indexed) {
      final child = layoutChild(i, BoxConstraints.loose(size));
      final at = _place(size, child, angle);
      positionChild(i, at);
      if (at.dy + child.height <= middle) {
        over = math.max(over, at.dy + child.height);
      } else if (at.dy >= middle) {
        under = math.min(under, at.dy);
      }
    }
    // The value stands in the middle, or between the figures over and under the
    // middle where it would touch them there.
    final words = layoutChild(value, BoxConstraints.loose(size));
    final half = words.height / 2;
    final clear = middle - half - over >= 4 && under - middle - half >= 4;
    positionChild(
      value,
      Offset(
        (size.width - words.width) / 2,
        (clear ? middle : (over + under) / 2) - half,
      ),
    );
  }

  // As far out along [angle] as the box can stand with its farthest corner
  // inside [edge].
  Offset _place(Size size, Size child, double angle) {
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
  bool shouldRelayout(_DialWords old) =>
      !listEquals(old.angles, angles) || old.edge != edge;
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.start,
    required this.sweep,
    required this.at,
    required this.radius,
    required this.width,
    required this.groove,
    required this.fill,
  });

  final double start;
  final double sweep;
  final double at;
  final double radius;
  final double width;
  final Color groove;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: o, radius: radius);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width;
    canvas
      ..drawArc(rect, start, sweep, false, line..color = groove)
      ..drawArc(rect, start, at - start, false, line..color = fill)
      ..drawCircle(
        o + Offset(math.cos(at), math.sin(at)) * radius,
        8,
        Paint()..color = fill,
      );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.start != start ||
      old.sweep != sweep ||
      old.at != at ||
      old.radius != radius ||
      old.groove != groove ||
      old.fill != fill;
}

/// A colour picker: an area for saturation and brightness, a slider for the hue
/// and one for the opacity, and the colour with its hex code.
///
/// {@category Inputs}
class PolariscopeColorPicker extends StatefulWidget {
  /// A colour picker at [value].
  const PolariscopeColorPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.style,
  });

  /// The colour.
  final Color value;

  /// Called with each new colour.
  final ValueChanged<Color> onChanged;

  /// Whether the opacity can be chosen too.
  final bool showAlpha;

  /// Its style, over [PolariscopeThemeData.colorPickerStyle].
  ///
  /// Uses `foregroundColor`, `textStyle` and `sideColor`, and
  /// [PolariscopeBands] and [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  State<PolariscopeColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<PolariscopeColorPicker> {
  late final RawColorController _controller = RawColorController(widget.value)
    ..addListener(_moved);
  bool _syncing = false;

  void _moved() {
    if (_syncing) return;
    final next = _controller.color;
    if (next != widget.value) widget.onChanged(next);
    setState(() {});
  }

  @override
  void didUpdateWidget(PolariscopeColorPicker old) {
    super.didUpdateWidget(old);
    if (widget.value != _controller.color) {
      _syncing = true;
      _controller.value = HSVColor.fromColor(widget.value);
      _syncing = false;
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_moved)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => dressed(context, [
    widget.style,
    PolariscopeTheme.of(context).colorPickerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const strip = 18.0;
    return RawColorPicker(
      controller: _controller,
      showAlpha: widget.showAlpha,
      areaHeight: 160,
      areaBuilder: (context, area) => _ColorArea(hue: area.color.hue),
      areaThumbBuilder: (context, area) =>
          _Handle(states: area.states, color: area.color.toColor()),
      trackBuilder: (context, channel, color) => SizedBox(
        height: strip,
        child: CustomPaint(
          painter: _StripPainter(
            channel: channel,
            color: color,
            rtl: rtl,
            checker: c.rule,
            ground: c.stage,
          ),
        ),
      ),
      thumbBuilder: (context, states) =>
          _Handle(states: states, color: _controller.color),
      layoutBuilder: (context, parts) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, p) in parts.indexed) ...[
            if (i > 0) Gap(i == 1 ? 14 : 10),
            p,
          ],
          const Gap(12),
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: _controller.color,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.rule),
                ),
              ),
              const Gap(10),
              Text(
                _controller.hex,
                style: theme.textTheme.body.copyWith(
                  color: c.ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The area for saturation and brightness. It is the same in a right-to-left
/// language.
class _ColorArea extends StatelessWidget {
  const _ColorArea({required this.hue});

  final double hue;

  @override
  Widget build(BuildContext context) {
    final pure = HSVColor.fromAHSV(1, hue, 1, 1).toColor();
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    final corners = BorderRadius.circular(
      cornerOf(PolariscopeTheme.of(context), 12),
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: corners,
        gradient: LinearGradient(colors: [white, pure]),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: corners,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [black.withValues(alpha: 0), black],
          ),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _StripPainter extends CustomPainter {
  _StripPainter({
    required this.channel,
    required this.color,
    required this.rtl,
    required this.checker,
    required this.ground,
  });

  final RawColorChannel channel;
  final HSVColor color;
  final bool rtl;
  final Color checker;
  final Color ground;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));
    final List<Color> colors;
    if (channel == RawColorChannel.hue) {
      colors = [
        for (var i = 0; i <= 6; i++)
          HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
      ];
    } else {
      // Opacity shows over a checker, so a clear end reads as clear.
      canvas
        ..save()
        ..clipRRect(rr)
        ..drawRect(rect, Paint()..color = ground);
      final cell = size.height / 2;
      final p = Paint()..color = checker;
      for (var x = 0.0; x < size.width; x += cell) {
        for (var y = 0.0; y < size.height; y += cell) {
          if (((x / cell).round() + (y / cell).round()).isEven) {
            canvas.drawRect(Rect.fromLTWH(x, y, cell, cell), p);
          }
        }
      }
      canvas.restore();
      colors = [color.withAlpha(0).toColor(), color.withAlpha(1).toColor()];
    }
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          colors: rtl ? colors.reversed.toList() : colors,
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_StripPainter old) =>
      old.channel != channel ||
      old.color != color ||
      old.rtl != rtl ||
      old.checker != checker ||
      old.ground != ground;
}

/// The handle of a colour picker, filled with the colour.
class _Handle extends StatelessWidget {
  const _Handle({required this.states, required this.color});

  final Set<WidgetState> states;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = PolariscopeTheme.of(context).colors;
    const d = 26.0;
    return Center(
      child: SizedBox.square(
        dimension: d,
        child: Moulding(
          mould: Mould(
            ground: c.raised,
            radius: d / 2,
            // The swatch is the colour picked, and nothing else at rest: a press or the focus tint
            // shows through it as lighter and deeper bands, never another hue.
            bands: PolariscopeBands.none,
            print: MouldPrint(
              color: color.withValues(alpha: 1),
              keepsHue: true,
            ),
          ),
          pressed: pressedIn(states) || states.contains(WidgetState.dragged),
          focused: focusedIn(states),
          core: 8,
        ),
      ),
    );
  }
}

/// A column of a [PolariscopeWheelPicker].
typedef PolariscopeWheelColumn = RawPickerColumn;

/// One or more wheels with options, turned by dragging or with the arrow keys.
///
/// {@category Inputs}
class PolariscopeWheelPicker extends StatelessWidget {
  /// A picker with [columns], at [selection].
  const PolariscopeWheelPicker({
    super.key,
    required this.columns,
    required this.selection,
    required this.onChanged,
    this.semanticLabel,
    this.visibleItemCount = 5,
    this.style,
  });

  /// The columns.
  final List<PolariscopeWheelColumn> columns;

  /// The index of the chosen option in each column.
  final List<int> selection;

  /// Called with the new selection when a column stops; null disables it.
  final ValueChanged<List<int>>? onChanged;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// How many options of a column are visible.
  final int visibleItemCount;

  /// Its style, over [PolariscopeThemeData.wheelPickerStyle].
  ///
  /// Uses `foregroundColor` and `textStyle`, and [PolariscopeBands] and
  /// [PolariscopeEffects].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    PolariscopeTheme.of(context).wheelPickerStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final enabled = onChanged != null;
    final extent = math.max(
      40.0,
      MediaQuery.textScalerOf(context).scale(16) * 1.4 + 14,
    );
    return RawPicker(
      columns: (_) => columns,
      selection: selection,
      onChanged: onChanged,
      itemExtent: extent,
      visibleItemCount: visibleItemCount,
      semanticLabel: semanticLabel,
      itemBuilder: (context, item) => Center(
        child: Text(
          item.label,
          maxLines: 1,
          style: theme.textTheme.body.copyWith(
            color: !enabled || !item.enabled
                ? c.annealedInk
                : item.selected
                ? c.ink
                : c.inkSoft,
            fontFeatures: const [FontFeature.tabularFigures()],
            fontVariations: [FontVariation.weight(item.selected ? 600 : 460)],
          ),
        ),
      ),
      columnBuilder: (context, details, wheel) => PointerHeld(
        enabled: enabled,
        // The lens: a clear key across the drum's middle row that takes the
        // column's focus and the finger's load. It hears the pointer over
        // the whole drum: a mouse or a finger on the drum loads the lens
        // where it is, kept to the lens.
        builder: (context, held) => Moulding(
          kind: PolariscopeWheelPicker,
          mould: Mould(
            ground: enabled ? groundOf(context) : c.annealed,
            radius: cornerOf(theme, 10),
            residual: 0.6,
            annealed: !enabled,
          ),
          insets: EdgeInsets.symmetric(
            vertical: extent * (visibleItemCount - 1) / 2,
          ),
          pressed:
              held ||
              details.states.contains(WidgetState.dragged) ||
              pressedIn(details.states),
          focused: focusedIn(details.states),
          enabled: enabled,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // The drum turns away: rows fade out as they fold over its top
              // and bottom, never sliced at its edge. The lens stays clear
              // with a row either side of it.
              _Faded(
                axis: Axis.vertical,
                stops: (height) {
                  final reach = ((height - extent) / 2 - extent * 0.3) / height;
                  if (reach <= 0) return const [0, 0, 0, 1, 1, 1];
                  return [0, reach / 2, reach, 1 - reach, 1 - reach / 2, 1];
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: wheel,
                ),
              ),
            ],
          ),
        ),
      ),
      layoutBuilder: (context, list) => Row(
        children: [
          for (final (i, col) in list.indexed) ...[
            if (i > 0) const Gap(6),
            Expanded(child: col),
          ],
        ],
      ),
    );
  }
}
