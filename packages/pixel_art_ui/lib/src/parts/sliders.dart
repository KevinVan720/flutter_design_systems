import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/canvas.dart';
import '../grid/device_box.dart';
import '../grid/grid.dart';
import '../grid/shape.dart';
import '../theme/colors.dart';
import '../theme/materials.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'charts.dart' show pixelSeriesRamps;
import 'common.dart';
import 'focus.dart';

export 'package:ui_core/ui_core.dart' show RawMeterPart;

/// A range's two ends.
///
/// {@category Forms}
typedef PixelRangeValues = RawRangeValues;

/// A slider with two thumbs on one sunken track, the run between them in
/// the fill colour. The thumbs cannot cross; each is a tab stop the arrow
/// keys step, and a press on the track moves the nearer one.
///
/// ```dart
/// PixelRangeSlider(
///   values: price,
///   max: 100,
///   divisions: 20,
///   startLabel: 'Lowest price',
///   endLabel: 'Highest price',
///   onChanged: (v) => setState(() => price = v),
/// )
/// ```
///
/// {@category Forms}
class PixelRangeSlider extends StatelessWidget {
  /// A range slider at [values].
  const PixelRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.minGap = 0,
    this.onChangeStart,
    this.onChangeEnd,
    this.startLabel,
    this.endLabel,
    this.semanticFormatterCallback,
    this.style,
  }) : assert(min < max);

  /// Where the thumbs are.
  final PixelRangeValues values;

  /// Called as a thumb moves; null turns it off.
  final ValueChanged<PixelRangeValues>? onChanged;

  /// The least value.
  final double min;

  /// The most value.
  final double max;

  /// How many steps; null for any value.
  final int? divisions;

  /// The least distance between the thumbs.
  final double minGap;

  /// Called when a drag starts.
  final ValueChanged<PixelRangeValues>? onChangeStart;

  /// Called when a drag ends.
  final ValueChanged<PixelRangeValues>? onChangeEnd;

  /// What a screen reader calls the lower thumb.
  final String? startLabel;

  /// What a screen reader calls the upper thumb.
  final String? endLabel;

  /// A value's words for a screen reader.
  final String Function(double value)? semanticFormatterCallback;

  /// Overrides, over [PixelThemeData.sliderStyle], for each state: the
  /// track's filled run (`backgroundColor`, or a whole
  /// `PixelStyleSlots.ramp`) and the thumbs' outline (`sideColor`).
  ///
  /// Reads only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final layers = [style, theme.sliderStyle];
    final relief = PixelStyleOf(layers, const {}).relief(theme.relief);
    return SizedBox(
      height: grid.art(14),
      child: RawRangeSlider(
        values: values,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        minGap: minGap,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        startLabel: startLabel,
        endLabel: endLabel,
        semanticFormatterCallback: semanticFormatterCallback,
        thumbSize: Size(grid.art(10), grid.art(14)),
        trackBuilder: (context, track) => PixelPaint(
          painter: (canvas) {
            final off = !track.enabled;
            final ty = (canvas.height - 5) ~/ 2;
            // Half a thumb at each end.
            const inset = 5;
            canvas.well(
              colors: c,
              effects: relief,
              corner: PixelCorners.small,
              y: ty,
              h: 5,
              disabled: off,
            );
            final span = canvas.width - 2 * inset;
            final from = inset + (span * track.start).round();
            final to = inset + (span * track.end).round();
            if (!off && to > from) {
              final fill = PixelStyleOf(layers, const {}).ramp(c.fill);
              canvas.startRect(from, ty + 1, to - from, 3, fill.face);
              if (relief.bevels) {
                canvas.startRect(from, ty + 1, to - from, 1, fill.light);
              }
            } else if (to > from) {
              // Off: the span still shows, in a denser dither.
              canvas.dither(
                canvas.rtl ? canvas.width - to : from,
                ty + 1,
                to - from,
                3,
                c.textFaint,
                8,
              );
            }
            final marks = divisions != null && divisions! <= 12
                ? divisions!
                : 4;
            for (var i = 0; i <= marks; i++) {
              canvas.rect(
                inset + (span * i / marks).round(),
                canvas.height - 1,
                1,
                1,
                c.textFaint,
              );
            }
          },
        ),
        thumbBuilder: (context, index, states) {
          final off = states.contains(WidgetState.disabled);
          final held =
              states.contains(WidgetState.pressed) ||
              states.contains(WidgetState.dragged);
          final hovered = states.contains(WidgetState.hovered);
          final look = PixelStyleOf(layers, states);
          return PixelFocusMark(
            shown: states.contains(WidgetState.focused),
            insets: const EdgeInsets.only(top: 2, bottom: 2),
            child: PixelPaint(
              size: (10, 14),
              painter: (canvas) {
                final t = PixelShape.box(10, 10, PixelCorners.large);
                final r = c.surface;
                final face = off
                    ? c.well.face
                    : held
                    ? r.shade
                    : hovered
                    ? Color.lerp(r.light, r.face, 0.5)!
                    : (c.isDark ? const Color(0xFFF4F4FF) : r.light);
                canvas.shape(t, face, dy: 2);
                if (look.relief(theme.relief).bevels && !off) {
                  final (light, shade) = t.erode().bevel(rtl: canvas.rtl);
                  canvas
                    ..runs(light, const Color(0xFFFFFFFF), dy: 2)
                    ..runs(
                      shade,
                      c.isDark ? const Color(0xFFB8BCE0) : c.well.band,
                      dy: 2,
                    );
                }
                canvas.runs(
                  t.outline(),
                  off ? c.textFaint : look.outline(c.well.edge),
                  dy: 2,
                );
                if (held) {
                  canvas.shape(
                    PixelShape.box(2, 2),
                    look.ramp(c.fill).face,
                    dx: 4,
                    dy: 6,
                  );
                }
              },
            ),
          );
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PixelRangeValues>('values', values))
      ..add(DoubleProperty('min', min))
      ..add(DoubleProperty('max', max));
  }
}

const _starRows = [
  '.....#.....',
  '.....#.....',
  '....###....',
  '....###....',
  '###########',
  '.#########.',
  '..#######..',
  '..#######..',
  '.####.####.',
  '.###...###.',
  '.#.......#.',
];

bool _starAt(int x, int y) =>
    y >= 0 && y < 11 && x >= 0 && x < 11 && _starRows[y][x] == '#';

// The star's first [columns] columns: all of it, or its edge alone.
PixelBitmap _star(int columns, {required bool edge}) => PixelBitmap([
  for (var y = 0; y < 11; y++)
    [
      for (var x = 0; x < 11; x++)
        x < columns &&
                _starAt(x, y) &&
                (!edge ||
                    !(_starAt(x - 1, y) &&
                        _starAt(x + 1, y) &&
                        _starAt(x, y - 1) &&
                        _starAt(x, y + 1)))
            ? '#'
            : '.',
    ].join(),
]);

final List<PixelBitmap> _starFaces = [
  for (var n = 0; n <= 11; n++) _star(n, edge: false),
];
final List<PixelBitmap> _starEdges = [
  for (var n = 0; n <= 11; n++) _star(n, edge: true),
];

/// A rating: a row of stars filled in gold up to [value], set by a press,
/// a drag, or the arrow keys (halves with [allowHalf]). Under a pointer the
/// stars up to it light paler, to show what a press would set. Read-only,
/// it shows any fraction (an average of 3.7).
///
/// ```dart
/// PixelRating(value: stars, onChanged: (v) => setState(() => stars = v), semanticLabel: 'Your rating')
/// ```
///
/// {@category Forms}
class PixelRating extends StatelessWidget {
  /// A rating at [value] of [count].
  const PixelRating({
    super.key,
    required this.value,
    required this.onChanged,
    this.count = 5,
    this.allowHalf = false,
    this.readOnly = false,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.style,
  });

  /// How many stars are filled: 0 to [count].
  final double value;

  /// Called with the new value; null turns it off.
  final ValueChanged<double>? onChanged;

  /// How many stars.
  final int count;

  /// Whether a star's first half sets a half.
  final bool allowHalf;

  /// Whether it only shows a value.
  final bool readOnly;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// Overrides, over [PixelThemeData.ratingStyle], for each state: the
  /// filled stars (`backgroundColor`, or a whole `PixelStyleSlots.ramp`)
  /// and the empty stars' outline (`sideColor`).
  ///
  /// Reads only `backgroundColor`, `sideColor` and `slots`.
  final PixelStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final layers = [style, theme.ratingStyle];
    // The star the brackets sit on: the last one filled.
    final marked = value <= 0 ? 0 : (value.ceil() - 1).clamp(0, count - 1);
    return RawRating(
      value: value,
      onChanged: onChanged,
      itemCount: count,
      allowHalf: allowHalf,
      readOnly: readOnly,
      semanticLabel: semanticLabel,
      focusNode: focusNode,
      autofocus: autofocus,
      mouseCursor: readOnly || onChanged == null
          ? SystemMouseCursors.basic
          : SystemMouseCursors.click,
      layoutBuilder: (context, items) =>
          Row(mainAxisSize: MainAxisSize.min, children: items),
      itemBuilder: (context, item) {
        final look = PixelStyleOf(layers, item.states);
        final ramp = look.ramp(c.warning);
        final off = item.states.contains(WidgetState.disabled);
        final held = item.states.contains(WidgetState.pressed);
        final lit = (11 * item.fill).round().clamp(0, 11);
        return PixelFocusMark(
          shown:
              item.states.contains(WidgetState.focused) && item.index == marked,
          gap: 0,
          child: PixelPaint(
            size: (13, 13),
            painter: (canvas) {
              final y = held ? 2 : 1;
              final rtl = canvas.rtl;
              canvas
                ..bitmap(_starFaces[11], 1, y, c.well.face, mirror: rtl)
                ..bitmap(
                  _starEdges[11],
                  1,
                  y,
                  off ? c.textFaint : look.outline(c.textMuted),
                  mirror: rtl,
                );
              if (lit > 0) {
                final face = off
                    ? (c.isDark
                          ? Color.lerp(c.textFaint, c.background, 0.5)!
                          : c.textFaint)
                    : (item.isPreview ? ramp.light : ramp.face);
                canvas
                  ..bitmap(_starFaces[lit], 1, y, face, mirror: rtl)
                  ..bitmap(
                    _starEdges[lit],
                    1,
                    y,
                    // In dark mode a status ramp's edge is as dark as the page:
                    // the star keeps the outline of an unlit one.
                    off
                        ? (c.isDark ? c.textFaint : c.textMuted)
                        : (c.isDark ? look.outline(c.textMuted) : ramp.edge),
                    mirror: rtl,
                  );
                if (look.relief(theme.relief).bevels && !off && lit >= 6) {
                  canvas.rect(rtl ? 7 : 5, y + 3, 1, 2, ramp.light);
                }
              }
            },
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(IntProperty('count', count));
  }
}

/// A measure in a known range (disk used, a battery, a score): a sunken
/// track of blocks lit up to [value]. With [low] and [high] the blocks take
/// the colour of how good the value is: good in the band [optimum] sits in,
/// a warning one band away, danger two away. It is a reading, not
/// progress: nothing moves by itself.
///
/// ```dart
/// PixelMeter(value: 0.82, high: 0.8, optimum: 0.2, semanticLabel: 'Disk used')
/// ```
///
/// {@category Feedback}
class PixelMeter extends StatelessWidget {
  /// A meter at [value] between [min] and [max].
  const PixelMeter({
    super.key,
    required this.value,
    this.min = 0,
    this.max = 1,
    this.low,
    this.high,
    this.optimum,
    this.semanticLabel,
    this.semanticValue,
    this.style,
  }) : assert(min < max),
       parts = null,
       total = null,
       freeLabel = null,
       formatValue = null,
       legend = true,
       onActivePartChanged = null;

  /// A meter of several [parts] of one whole, like what fills a disk: the track's
  /// blocks lit in each part's colour, and under it a line for each with its name
  /// and its value. A pointer, a tap or the arrow keys pick one, and the other
  /// blocks go out.
  ///
  /// ```dart
  /// PixelMeter.parts(
  ///   const [RawMeterPart('Photos', 84.2), RawMeterPart('Videos', 61)],
  ///   semanticLabel: 'Storage',
  ///   total: 256,
  ///   freeLabel: 'Free',
  ///   formatValue: (value) => '$value GB',
  /// )
  /// ```
  const PixelMeter.parts(
    List<RawMeterPart> this.parts, {
    super.key,
    this.total,
    this.freeLabel,
    this.formatValue,
    this.legend = true,
    this.onActivePartChanged,
    this.semanticLabel,
    this.style,
  }) : value = 0,
       min = 0,
       max = 1,
       low = null,
       high = null,
       optimum = null,
       semanticValue = null;

  /// The parts, in order ([PixelMeter.parts]); null: it measures one thing.
  final List<RawMeterPart>? parts;

  /// The whole the [parts] are of; null, or less than they are together: their
  /// sum.
  final double? total;

  /// What is left of [total], in words ("Free"), which makes it a part to pick
  /// as the others; null: only the dark blocks.
  final String? freeLabel;

  /// A part's value in words ("84.2 GB"); null: the reader's number alone.
  final String Function(double value)? formatValue;

  /// Whether each part has a line under the track with its name and its value.
  final bool legend;

  /// Hears the part picked, by its place in [parts], or [parts]' length for what
  /// is free; null: none.
  final ValueChanged<int?>? onActivePartChanged;

  /// The reading.
  final double value;

  /// The least it can be.
  final double min;

  /// The most it can be.
  final double max;

  /// Under this the reading is low.
  final double? low;

  /// Over this the reading is high.
  final double? high;

  /// Where the reading is best; the middle of the range when null.
  final double? optimum;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// The reading's words for a screen reader; its percentage when null.
  final String? semanticValue;

  /// Overrides, over [PixelThemeData.meterStyle]: the lit blocks
  /// (`backgroundColor`, or a whole `PixelStyleSlots.ramp`, over the
  /// colour of how good the value is) and the least size (`minimumSize`,
  /// 30 by 9 art pixels of its own). A meter of [parts] takes each part's own
  /// colour.
  ///
  /// Reads only `backgroundColor`, `minimumSize` and `slots`.
  final PixelStyle? style;

  int _band(double v) {
    final lo = low, hi = high;
    if (lo != null && v < lo) return 0;
    if (hi != null && v > hi) return 2;
    return 1;
  }

  /// The colour of the reading: the fill colour with no [low] or [high].
  PixelRamp rampOf(PixelColors colors) {
    if (low == null && high == null) return colors.fill;
    final best = optimum ?? (min + max) / 2;
    return switch ((_band(best) - _band(value)).abs()) {
      0 => colors.success,
      1 => colors.warning,
      _ => colors.danger,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (parts != null) return _PartsMeter(this);
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([style, theme.meterStyle], const {});
    final ramp = look.ramp(rampOf(c));
    final fraction = ((value - min) / (max - min)).clamp(0.0, 1.0);
    return Semantics(
      container: true,
      label: semanticLabel,
      value:
          semanticValue ??
          RawWidgetsLocalizations.of(context).formatPercent(fraction),
      child: PixelPaint(
        minSize: look.artMinimumSize(grid) ?? (27, 9),
        painter: (canvas) {
          canvas.well(
            colors: c,
            effects: look.relief(theme.relief),
            corner: PixelCorners.small,
          );
          // Blocks three wide, a pixel apart, a pixel inside the well.
          final room = canvas.width - 4;
          final blocks = (room + 1) ~/ 4;
          final lit = (blocks * fraction).round();
          final x0 = 2 + (room - (blocks * 4 - 1)) ~/ 2;
          for (var i = 0; i < blocks; i++) {
            final x = x0 + i * 4;
            if (i < lit) {
              canvas.startRect(x, 2, 3, canvas.height - 4, ramp.face);
              if (look.relief(theme.relief).bevels) {
                canvas.startRect(x, 2, 3, 1, ramp.light);
              }
            } else {
              canvas.startRect(x, 2, 3, canvas.height - 4, _unlit(c));
            }
          }
        },
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('low', low, defaultValue: null))
      ..add(DoubleProperty('high', high, defaultValue: null))
      ..add(IterableProperty<RawMeterPart>('parts', parts, defaultValue: null))
      ..add(DoubleProperty('total', total, defaultValue: null));
  }
}

// A block that is out.
Color _unlit(PixelColors c) => Color.lerp(c.well.face, c.textMuted, 0.28)!;

// A part's ramp: shaded from its own colour, else its place's as a chart's.
PixelRamp _rampOf(PixelColors c, RawPartsMeterDetails details, int i) {
  final ramps = pixelSeriesRamps(c);
  final usual = ramps[i % ramps.length];
  final own = details.parts[i].color;
  return own == null
      ? usual
      : PixelRamp.shaded(own, onFace: usual.onFace, edge: usual.edge);
}

// How dense the parts after the first of one ink are drawn, in turn; 0: in
// lines, a row on and a row off.
const List<int> _partLevels = [16, 8, 4, 12, 0];

// Draws a part's ink at [level] in the box at [x], [y].
void _partInk(
  PixelCanvas canvas,
  int x,
  int y,
  int w,
  int h,
  Color ink,
  int level,
) {
  if (level > 0) return canvas.dither(x, y, w, h, ink, level);
  for (var row = 0; row < h; row += 2) {
    canvas.rect(x, y + row, w, 1, ink);
  }
}

// The dither of each part's blocks: whole, but where a palette gives several
// parts one ink, or one so near that they read as one, only the first of them.
List<int> _levelsOf(PixelColors c, RawPartsMeterDetails details) {
  final inks = [
    for (var i = 0; i < details.parts.length; i++) _rampOf(c, details, i).face,
  ];
  bool alike(Color a, Color b) =>
      (a.r - b.r).abs() + (a.g - b.g).abs() + (a.b - b.b).abs() < 0.24;
  return [
    for (final (i, ink) in inks.indexed)
      _partLevels[inks.take(i).where((other) => alike(ink, other)).length %
          _partLevels.length],
  ];
}

class _PartsMeter extends StatelessWidget {
  const _PartsMeter(this.meter);

  final PixelMeter meter;

  @override
  Widget build(BuildContext context) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final look = PixelStyleOf([meter.style, theme.meterStyle], const {});
    final relief = look.relief(theme.relief);
    return RawPartsMeter(
      parts: meter.parts!,
      total: meter.total,
      freeLabel: meter.freeLabel,
      formatValue: meter.formatValue,
      onActivePartChanged: meter.onActivePartChanged,
      semanticLabel: meter.semanticLabel ?? '',
      motion: theme.motion.travel(3),
      builder: (context, details) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RawPartsMeterBar(
            child: PixelFocusMark(
              shown: details.states.contains(WidgetState.focused),
              child: PixelPaint(
                minSize: look.artMinimumSize(grid) ?? (30, 13),
                painter: (canvas) => _paint(canvas, c, relief, details),
              ),
            ),
          ),
          if (meter.legend) ...[const PixelGapY(3), _legend(context, details)],
        ],
      ),
    );
  }

  // Blocks three wide, a pixel apart, as a meter's; the least part has one.
  void _paint(
    PixelCanvas canvas,
    PixelColors c,
    PixelRelief relief,
    RawPartsMeterDetails details,
  ) {
    canvas.well(colors: c, effects: relief, corner: PixelCorners.small);
    final room = canvas.width - 4;
    final blocks = (room + 1) ~/ 4;
    final x0 = 2 + (room - (blocks * 4 - 1)) ~/ 2;
    final active = details.active;
    final levels = _levelsOf(c, details);
    // The part of each block; what no part has is free.
    final of = List<int>.filled(blocks, details.parts.length);
    var from = 0;
    for (final (i, part) in details.parts.indexed) {
      if (part.share <= 0) continue;
      final to = math.min(
        blocks,
        math.max(from + 1, ((part.start + part.share) * blocks).round()),
      );
      of.fillRange(from, to, i);
      from = to;
    }
    for (final (block, i) in of.indexed) {
      final x = x0 + block * 4;
      final free = i == details.parts.length;
      final lit = free ? active == i : active == null || active == i;
      final ramp = free ? null : _rampOf(c, details, i);
      if (lit && ramp != null && levels[i] < 16) {
        // Its ink in a dither, a whole line at its head and foot, so that a
        // block keeps its shape.
        final at = canvas.rtl ? canvas.width - x - 3 : x;
        _partInk(canvas, at, 2, 3, canvas.height - 4, ramp.face, levels[i]);
        canvas
          ..startRect(x, 2, 3, 1, ramp.face)
          ..startRect(x, canvas.height - 3, 3, 1, ramp.face);
        continue;
      }
      canvas.startRect(
        x,
        2,
        3,
        canvas.height - 4,
        !lit ? _unlit(c) : (ramp?.face ?? c.textMuted),
      );
      if (lit && ramp != null && relief.bevels) {
        canvas
          ..startRect(x, 2, 3, 1, ramp.light)
          ..startRect(x, canvas.height - 3, 3, 1, ramp.shade);
      }
      // A part that is out keeps a line of its colour at its foot.
      if (!lit && ramp != null) {
        canvas.startRect(x, canvas.height - 4, 3, 2, ramp.face);
      }
    }
  }

  Widget _legend(BuildContext context, RawPartsMeterDetails details) {
    final theme = PixelTheme.of(context);
    final c = theme.colors;
    final grid = PixelGrid.of(context);
    final all = [...details.parts, ?details.free];
    final levels = _levelsOf(c, details);
    Widget row(int i) {
      final free = i == details.parts.length;
      final picked = details.active == i;
      final ink = free ? _unlit(c) : _rampOf(c, details, i).face;
      return RawPartsMeterItem(
        index: i,
        child: PixelPaint(
          minSize: (0, 16),
          painter: (canvas) {
            if (!picked) return;
            canvas.shape(
              PixelShape.box(canvas.width, canvas.height, PixelCorners.small),
              c.isDark
                  ? Color.lerp(c.surface.face, c.surface.light, .5)!
                  : c.well.shade,
            );
          },
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: RawTapTargets.of(context).sizeOn().height,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: grid.art(4),
                vertical: grid.art(2),
              ),
              child: Row(
                children: [
                  PixelPaint(
                    size: (7, 7),
                    painter: (canvas) {
                      canvas
                        ..rect(0, 0, 7, 7, c.edge)
                        ..rect(1, 1, 5, 5, c.well.face);
                      _partInk(canvas, 1, 1, 5, 5, ink, free ? 16 : levels[i]);
                    },
                  ),
                  const PixelGapX(4),
                  // The value goes under its name where both have no room.
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: grid.art(4),
                      children: [
                        PixelText(
                          all[i].label,
                          style: theme.textTheme.body.copyWith(color: c.text),
                        ),
                        PixelText(
                          all[i].valueText,
                          style: theme.textTheme.body.copyWith(
                            color: picked ? c.text : c.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // The rows reach past the track at both sides, so that their marks and
        // values stand in line with its ends.
        const gap = 4, past = 4;
        final wide = grid.floor(box.maxWidth) + 2 * past;
        final two =
            wide >= (100 * PixelTheme.textScaleOf(context)).round() * 2 + gap;
        final across = two ? (wide - gap) ~/ 2 : wide;
        return OverflowBox(
          maxWidth: grid.art(wide),
          fit: OverflowBoxFit.deferToChild,
          child: Wrap(
            spacing: grid.art(gap),
            children: [
              for (var i = 0; i < all.length; i++)
                SizedBox(width: grid.art(across), child: row(i)),
            ],
          ),
        );
      },
    );
  }
}
