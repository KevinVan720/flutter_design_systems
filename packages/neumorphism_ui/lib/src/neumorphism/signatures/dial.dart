// The dials, cast from the wall: a fluted setting dial, the same dial counting a span of time, the small gauge, the knob. Each is an
// object, so each keeps its circle; no sentence ever stands on one. A dome holds a figure and two short lines at most.
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart'
    show
        RawChartBounds,
        RawDialPicker,
        RawGauge,
        RawLinearGradient,
        RawWidgetsLocalizations;

import '../helpers/icon_slot.dart';

import '../controls.dart';
import '../localizations.dart';
import '../frames.dart';
import '../helpers/geometry.dart';
import '../helpers/inner_shade.dart';
import '../helpers/reach.dart' show NeumorphicSurfacePlace;
import '../chrome_metrics.dart';
import '../helpers/part_layout.dart';
import '../theme.dart';
import '../component_themes.dart';
import '../styled.dart';
import '../helpers/moulded.dart';
import '../helpers/pointer_depth.dart' show neumorphicPaintHoverSwell;
import '../helpers/relief.dart' show NeumorphicReliefDepth, neumorphicElevation;

double _ang(double v, double lo, double hi) =>
    -135 + 270 * ((v - lo) / (hi - lo)).clamp(0.0, 1.0);

/// A line on the scale of a dial.
typedef _Tick = ({double deg, int rank, bool on});

/// How far the numbers on a scale grow with the user's text size. Larger ones would touch each other.
const double _faceTextScale = 1.3;

/// Builds a dial whose scale numbers grow only up to [_faceTextScale]. [build] also gets the user's text size, for all
/// other texts.
Widget _instrument(
  BuildContext context,
  Widget Function(BuildContext context, TextScaler reader) build,
) {
  final reader = MediaQuery.textScalerOf(context);
  return MediaQuery.withClampedTextScaling(
    maxScaleFactor: _faceTextScale,
    child: Builder(builder: (context) => build(context, reader)),
  );
}

/// The [child] in the user's text size, inside a dial.
Widget _atReader(BuildContext context, TextScaler reader, Widget child) =>
    MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: reader),
      child: child,
    );

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.c,
    required this.flat,
    required this.large,
    required this.ticks,
    required this.arcTo,
    required this.gradFrom,
    required this.gradTo,
    this.notch,
    required this.bead,
    required this.beadR,
    required this.elevation,
  });
  final NeumorphicColors c;
  final bool flat, large;
  final List<_Tick> ticks;
  final double arcTo;
  final Offset gradFrom, gradTo;
  final double? notch;
  final double bead, beadR;
  final NeumorphicReliefDepth elevation;

  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 400;
    final mid = s.center(Offset.zero);
    Rect ring(double f) =>
        Rect.fromCircle(center: mid, radius: s.width * f / 2);
    final body = ring(1),
        moat = ring(.75),
        collar = ring(.61),
        dome = ring(.52);
    double u(double small, double big) => large ? big : small;

    neumorphicPaintRaised(
      canvas,
      neumorphicOval(body),
      c,
      light: (Offset(-u(14, 24), -u(14, 24)), u(30, 54)),
      dark: (Offset(u(16, 28), u(16, 28)), u(36, 64)),
      darkColor: c.shadowDeep,
      flat: flat,
      elevation: elevation,
    );
    if (flat) {
      canvas.drawOval(body.deflate(.5), neumorphicStrokePaint(c.quiet, 1));
    }
    neumorphicPaintPressed(
      canvas,
      neumorphicOval(moat),
      c,
      light: (Offset(-u(8, 12), -u(8, 12)), u(16, 26)),
      dark: (Offset(u(9, 14), u(9, 14)), u(18, 28)),
      flat: flat,
      elevation: elevation,
    );
    if (flat) canvas.drawOval(moat, neumorphicStrokePaint(c.quiet, 1));

    Offset at(double r, double deg) =>
        neumorphicDialPoint(mid.dx, mid.dy, r * k, deg);
    for (final t in ticks) {
      // The scale gives way round where it is now: a tick beside the long one (the set point's lit tick half a
      // degree on) read as a doubled stroke, //. The set point still shows in the arc's bead and the readout.
      if (notch != null && (t.deg - notch!).abs() < 5) continue;
      final (r0, r1) = switch (t.rank) {
        2 => (176.0, 194.0),
        1 => (181.0, 192.0),
        _ => (184.0, 191.0),
      };
      final color = t.on
          ? c.mark
          : t.rank == 2
          ? c.text
          : c.quiet;
      canvas.drawLine(
        at(r0, t.deg),
        at(r1, t.deg),
        neumorphicStrokePaint(
          color,
          (t.on || t.rank == 2 ? 2.6 : 1.6) * k.clamp(.8, 1.2),
        ),
      );
    }

    final from = -135.0;
    if (arcTo > from) {
      void arc(Paint paint) =>
          neumorphicDialArc(canvas, mid, 136 * k, from, arcTo, paint);
      if (!flat) {
        arc(neumorphicStrokePaint(c.mark.withValues(alpha: .10), 30 * k));
      }
      arc(
        neumorphicStrokePaint(c.mark, 14 * k)
          ..shader = _gradient(
            gradFrom.scale(k, k) + (mid - Offset(s.width / 2, s.width / 2)),
            gradTo.scale(k, k) + (mid - Offset(s.width / 2, s.width / 2)),
          ),
      );
    }
    // Where it is now: the scale's one long tick, reaching in from the scale toward the arc. A solid ink wedge there
    // read as a stray cursor, an ink body of its own (law 5), fighting the knob and the lit ticks.
    if (notch != null) {
      canvas.drawLine(
        at(162, notch!),
        at(196, notch!),
        neumorphicStrokePaint(c.text, 3 * k.clamp(.8, 1.2)),
      );
    }

    neumorphicPaintRaised(
      canvas,
      neumorphicOval(collar),
      c,
      light: (Offset(-u(7, 11), -u(7, 11)), u(16, 24)),
      dark: (Offset(u(9, 14), u(9, 14)), u(20, 32)),
      darkColor: c.shadowDeep,
      flat: flat,
      elevation: elevation,
    );
    if (flat) canvas.drawOval(collar, neumorphicStrokePaint(c.quiet, 1));
    // Each flute's shade stands past its lit stroke, away from the light: clockwise under a light at the top left.
    final past = c.lit(const Offset(1.7, 0)).dx;
    for (var i = 0; i < 80; i++) {
      final a = i * 4.5;
      final w = 1.5 * k.clamp(.75, 1.2);
      canvas.drawLine(
        at(109, a),
        at(119, a),
        neumorphicStrokePaint(c.fluteHighlight, w),
      );
      canvas.drawLine(
        at(109, a + past),
        at(119, a + past),
        neumorphicStrokePaint(c.fluteShadow, w),
      );
    }

    neumorphicPaintRaised(
      canvas,
      neumorphicOval(dome),
      c,
      light: (Offset(-u(4, 6), -u(4, 6)), u(10, 14)),
      lightColor: c.highlightSoft,
      dark: (Offset(u(7, 11), u(7, 11)), u(16, 24)),
      surface: neumorphicRadialGradient(
        dome,
        c.litAcross(.34),
        .28,
        [c.domeLight, c.domeMid, c.domeDark],
        const [0, .46, 1],
      ),
      flat: flat,
      elevation: elevation,
    );
    if (flat) canvas.drawOval(dome, neumorphicStrokePaint(c.quiet, 1));

    if (arcTo > from || bead >= from) {
      final b = at(136, bead);
      final box = Rect.fromCircle(center: b, radius: beadR);
      neumorphicPaintRaised(
        canvas,
        neumorphicOval(box),
        c,
        light: (const Offset(-2, -2), 4),
        lightColor: c.highlightSoft,
        dark: (const Offset(3, 3), 7),
        darkColor: c.shadowDeep,
        surface: neumorphicLinearGradient(box, c.litAngle(145), [
          c.domeLight,
          c.domeMid,
        ]),
        flat: flat,
        elevation: elevation,
      );
      if (flat) canvas.drawOval(box, neumorphicStrokePaint(c.quiet, 1));
      canvas.drawCircle(b, beadR / 3, neumorphicFillPaint(c.mark));
    }
  }

  Shader _gradient(Offset a, Offset b) => RawLinearGradient(
    colors: [c.markHi, c.mark],
  ).createShader(Rect.fromPoints(a, b), textDirection: TextDirection.ltr);

  @override
  bool shouldRepaint(_DialPainter o) =>
      o.c != c ||
      o.flat != flat ||
      o.large != large ||
      o.arcTo != arcTo ||
      o.notch != notch ||
      o.bead != bead ||
      o.beadR != beadR ||
      o.elevation != elevation ||
      o.gradFrom != gradFrom ||
      o.gradTo != gradTo ||
      o.ticks.length != ticks.length ||
      !_sameTicks(o.ticks, ticks);
  bool _sameTicks(List<_Tick> a, List<_Tick> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// A number with a degree sign, centred without the sign, which is [hang] further out.
Widget _hung(String figure, TextStyle style, double hang) {
  final text = Text(figure, textAlign: TextAlign.center, style: style);
  return figure.endsWith('°') && hang != 0
      ? Transform.translate(offset: Offset(hang, 0), child: text)
      : text;
}

bool _dialWordsFit(
  BuildContext context,
  double width,
  double height,
  List<(String?, TextStyle)> words, {
  double extraWidth = 0,
  TextScaler? scaler,
}) {
  var usedHeight = 4.0;
  for (final (word, style) in words) {
    if (word == null) continue;
    final painter = TextPainter(
      text: TextSpan(text: word, style: style),
      textDirection: Directionality.of(context),
      textScaler: scaler ?? MediaQuery.textScalerOf(context),
    )..layout();
    final fits = painter.width + extraWidth <= width;
    usedHeight += painter.height;
    painter.dispose();
    if (!fits) return false;
  }
  return usedHeight <= height;
}

Widget _dialReadout({
  required BuildContext context,
  String? figure,
  required TextStyle figureStyle,
  String? label,
  Widget? icon,
  required TextStyle labelStyle,
  String? sub,
  required TextStyle subStyle,
  double hang = 0,
}) {
  return Directionality(
    textDirection: Directionality.of(context),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text.rich(
            TextSpan(
              children: [
                if (icon != null)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: neumorphicIconSlot(
                        icon,
                        size: labelStyle.fontSize,
                        color: labelStyle.color,
                      ),
                    ),
                  ),
                TextSpan(text: label),
              ],
            ),
            textAlign: TextAlign.center,
            style: labelStyle,
          ),
          const SizedBox(height: 2),
        ],
        if (figure != null) _hung(figure, figureStyle, hang),
        if (sub != null) ...[
          const SizedBox(height: 2),
          Text(sub, textAlign: TextAlign.center, style: subStyle),
        ],
      ],
    ),
  );
}

/// A large dial for the most important value of a page, such as the temperature of a room, with a button for less and
/// one for more. A long line on its scale shows the current value, [now]. Put it directly on the page and not into a
/// card.
///
/// With [compact] it is small on a phone, with its text beside it.
///
/// ```dart
/// NeumorphicDial(value: 21.5, min: 10, max: 30, now: 21, label: 'Rising to', labelIcon: Icon(NeumorphicGlyphs.flame), figure: '21.5°', sub: 'Now 21.0°', onDecrease: () {}, onIncrease: () {})
/// ```
class NeumorphicDial extends StatelessWidget {
  /// A dial at [value], with [figure] in its middle.
  const NeumorphicDial({
    super.key,
    this.style,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.now,
    this.step,
    this.major,
    this.label,
    this.labelIcon,
    required this.figure,
    this.sub,
    this.caption,
    this.captionDetail,
    this.onDecrease,
    this.onIncrease,
    this.compact = false,
  });

  /// The value that is set, and the ends of the scale.
  final double value, min, max;

  /// The current value, as a long line on the scale; null shows none.
  final double? now;

  /// The distance between two lines of the scale, and between two of its numbers. Null takes a round number.
  final double? step, major;

  /// A short text above the number, such as "Heating". It has the accent colour.
  final String? label;

  /// An icon beside the label.
  final Widget? labelIcon;

  /// The number in the middle, as a text.
  final String figure;

  /// A short text below the number.
  final String? sub;

  /// A text below the dial, such as what it will do and when, and a second one below that.
  final String? caption, captionDetail;

  /// Called when the button for less is pressed; null disables it.
  final VoidCallback? onDecrease;

  /// Called when the button for more is pressed; null disables it.
  final VoidCallback? onIncrease;

  /// Whether it is small on a phone, with its text beside it.
  final bool compact;

  List<_Tick> _ticks(double lo, double hi, double st, double mj, double? n) {
    final count = ((hi - lo) / st + 1e-6).floor();
    final out = <_Tick>[];
    for (var i = 0; i <= count; i++) {
      final v = lo + i * st;
      final isMajor = ((v - lo) / mj - ((v - lo) / mj).round()).abs() < 1e-6;
      final isMid =
          !isMajor &&
          ((v - lo) / (st * 2) - ((v - lo) / (st * 2)).round()).abs() < 1e-6;
      final on =
          n != null && v >= math.min(n, value) && v <= math.max(n, value);
      out.add((
        deg: _ang(v, lo, hi),
        rank: isMajor ? 2 : (isMid ? 1 : 0),
        on: on,
      ));
    }
    return out;
  }

  /// The style; it overrides [NeumorphicThemeData.dialStyle]. Uses only `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and a [NeumorphicReliefStyle].
  final NeumorphicStyle? style;
  @override
  // A picture with things placed on it (its keys at its foot): one item for ui_core's keyline check, at its box.
  // An instrument's face: its scale's numerals grow with the text only so far (at twice the size they ran into their
  // ticks). The setting takes priority in the centre when space is tight.
  Widget build(BuildContext context) => _instrument(context, _build);

  Widget _build(BuildContext context, TextScaler reader) {
    final t = NeumorphicTheme.of(context);
    final lo = min;
    final hi = max > min ? max : min + 1;
    final mj = major ?? _roundSpan(hi - lo);
    final st = step ?? mj / 8;
    final v = value.clamp(lo, hi).toDouble();
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));

    if (compact && !t.desk) {
      // The band's words at the reader's own size, as every part's are; only the small dial's figure keeps the face's
      // limit (otherwise inside the instrument the words would stay at 1.3 while the page round them doubles).
      return _atReader(
        context,
        reader,
        NeumorphicHeroBand(
          style: style,
          object: MediaQuery.withClampedTextScaling(
            maxScaleFactor: _faceTextScale,
            child: NeumorphicMiniDial(
              value: v,
              min: lo,
              max: hi,
              now: now,
              figure: figure,
              live: true,
              size: 112,
              style: style,
            ),
          ),
          // The small dial carries the figure; its words name it and don't print it again ('4' in the dial and '4'
          // beside it). With a caption of its own, the name stands over the caption.
          overline: caption == null ? null : label,
          title: caption ?? label ?? figure,
          body: sub,
          // The pair's faces span its slot: less's on the start (the words' keyline when the pair wraps under them),
          // more's on the end (the row's end keyline beside them), ten apart as ever.
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NeumorphicSurfacePlace(
                alignment: AlignmentDirectional.centerStart,
                child: NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.remove),
                  iconSize: look.iconSize,
                  semanticLabel: NeumorphicLocalizations.of(context).less,
                  onPressed: onDecrease,
                ),
              ),
              SizedBox(width: _pairGap(context)),
              NeumorphicSurfacePlace(
                alignment: AlignmentDirectional.centerEnd,
                child: NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.add),
                  iconSize: look.iconSize,
                  semanticLabel: NeumorphicLocalizations.of(context).more,
                  onPressed: onIncrease,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final large = t.desk;
    return LayoutBuilder(
      builder: (context, box) => _whole(
        context,
        t,
        math.min(
          neumorphicSizeOf(
            look,
            Size.square(large ? 530.0 : 340.0),
          ).shortestSide,
          box.maxWidth,
        ),
        box.maxWidth,
        lo,
        hi,
        st,
        mj,
        v,
        reader,
      ),
    );
  }

  Widget _whole(
    BuildContext context,
    NeumorphicThemeData t,
    double size,
    double column,
    double lo,
    double hi,
    double st,
    double mj,
    double v,
    TextScaler reader,
  ) {
    final c = t.colors;
    final large = t.desk;
    final flat = NeumorphicFlatScope.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final labelStyle = (large ? t.textTheme.body : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w700, color: c.pigmentText)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final subStyle = (large ? t.textTheme.body : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w600, color: c.textTertiary)
        .tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final big =
        (large
                ? t.textTheme.text(
                    112,
                    104,
                    weight: FontWeight.w200,
                    tracking: -.04,
                  )
                : t.textTheme.text(
                    64,
                    64,
                    weight: FontWeight.w200,
                    tracking: -.04,
                  ))
            .copyWith(color: look.foregroundColor);
    final numbers = (large ? t.textTheme.caption : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w700, color: c.textSecondary)
        .tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);

    final iconWidth = labelIcon == null ? 0.0 : (labelStyle.fontSize ?? 14) + 4;
    bool fits(double width, double height, TextStyle digits) => _dialWordsFit(
      context,
      width,
      height,
      [(label, labelStyle), (figure, digits), (sub, subStyle)],
      extraWidth: iconWidth,
      scaler: reader,
    );
    final roomy = fits(size * .46, size * .46, big);
    final width = size * (roomy ? .46 : .58);
    final height = size * (roomy ? .46 : .50);
    final digits = roomy
        ? big
        : t.textTheme.text(
            large ? 70 : 40,
            large ? 70 : 40,
            weight: FontWeight.w200,
            tracking: -.04,
          );
    final allInside = roomy || fits(width, height, digits);
    final figureInside =
        allInside ||
        _dialWordsFit(context, width, height, [
          (figure, digits),
        ], scaler: reader);
    Widget readout({required bool showFigure, required bool showWords}) =>
        _atReader(
          context,
          reader,
          _dialReadout(
            context: context,
            figure: showFigure ? figure : null,
            figureStyle: figureInside ? digits : big,
            label: showWords ? label : null,
            icon: labelIcon,
            labelStyle: labelStyle,
            sub: showWords ? sub : null,
            subStyle: subStyle,
            hang: roomy ? (large ? 10 : 6) : 0,
          ),
        );

    final labels = <Widget>[];
    final tickHeight = math.max(
      20.0,
      MediaQuery.textScalerOf(context).scale(20),
    );
    final tickWidth = math.max(
      60.0,
      MediaQuery.textScalerOf(context).scale(60),
    );
    final spans = ((hi - lo) / mj + 1e-6).floor();
    for (var i = 0; i <= spans; i++) {
      final val = lo + i * mj;
      final word = NeumorphicLocalizations.of(context).formatNumber(val);
      final measure = TextPainter(
        text: TextSpan(text: word, style: numbers),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      // Keep the complete label rectangle inside the circular face. The usual
      // tick radius is unchanged; small faces bring enlarged words inward.
      final halfDiagonal =
          math.sqrt(
            measure.width * measure.width + measure.height * measure.height,
          ) /
          2;
      final labelRadius = math.min(
        160 * size / 400,
        math.max(0.0, size / 2 - halfDiagonal - 1),
      );
      measure.dispose();
      final p = neumorphicDialPoint(
        size / 2,
        size / 2,
        labelRadius,
        _ang(val, lo, hi),
      );
      labels.add(
        Positioned(
          left: p.dx - tickWidth / 2,
          top: p.dy - tickHeight / 2,
          width: tickWidth,
          height: tickHeight,
          child: Center(child: Text(word, maxLines: 1, style: numbers)),
        ),
      );
    }

    final dial = Directionality(
      textDirection: TextDirection.ltr,
      child: neumorphicOwnSize(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DialPainter(
                  c: c,
                  flat: flat,
                  large: large,
                  ticks: _ticks(lo, hi, st, mj, now),
                  arcTo: _ang(v, lo, hi),
                  gradFrom: const Offset(60, 330),
                  gradTo: const Offset(250, 60),
                  notch: now == null ? null : _ang(now!, lo, hi),
                  bead: _ang(v, lo, hi),
                  beadR: 12,
                  elevation: neumorphicElevation(t, look, ofPieces: true),
                ),
              ),
            ),
            ...labels,
            if (figureInside)
              Positioned.fill(
                child: Center(
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Center(
                      child: readout(showFigure: true, showWords: allInside),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final keySize = large ? 72.0 : 52.0;
    final keyIcon = large ? 28.0 : 20.0;
    // The keys belong to the dial: in a very wide column they stay beside it, not out at the column's edges. Where the
    // column is narrow they would sit on the plate's rim; they drop under its foot until a key's own radius of ground
    // shows between them and the plate.
    final stageWidth = math.min(column, size + 2 * keySize);
    final k = keySize / 2;
    final across = stageWidth / 2 - k;
    final reach = size / 2 + 2 * k;
    final drop = math.max(
      0.0,
      math.sqrt(math.max(0.0, reach * reach - across * across)) -
          (size / 2 - k),
    );
    final stage = Center(
      heightFactor: 1,
      child: SizedBox(
        width: stageWidth,
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: drop),
              child: Center(heightFactor: 1, child: dial),
            ),
            // The keys stand by the scale's ends, less by its low end and more by its high: the scale turns clockwise
            // in any reading direction (a dial is not mirrored), so they do not swap in right to left.
            Positioned(
              left: 0,
              bottom: 0,
              child: NeumorphicSurfacePlace(
                alignment: _left(context),
                child: NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.remove),
                  size: keySize,
                  iconSize: look.iconSize ?? keyIcon,
                  semanticLabel: NeumorphicLocalizations.of(context).less,
                  onPressed: onDecrease,
                ),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: NeumorphicSurfacePlace(
                alignment: _right(context),
                child: NeumorphicRoundButton(
                  neumorphicGlyph(context, RawGlyph.add),
                  size: keySize,
                  iconSize: look.iconSize ?? keyIcon,
                  semanticLabel: NeumorphicLocalizations.of(context).more,
                  onPressed: onIncrease,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    final whole = NeumorphicColumn(
      gap: large ? 28 : 24,
      children: [
        if (!figureInside) readout(showFigure: true, showWords: true),
        stage,
        if (figureInside && !allInside && (label != null || sub != null))
          readout(showFigure: false, showWords: true),
        if (caption != null) _Say(say: caption!, note: captionDetail),
      ],
    );
    final room = look.padding(Directionality.of(context));
    return room == null ? whole : Padding(padding: room, child: whole);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100))
      ..add(DoubleProperty('now', now, defaultValue: null))
      ..add(DoubleProperty('step', step, defaultValue: null))
      ..add(DoubleProperty('major', major, defaultValue: null))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('labelIcon', labelIcon, defaultValue: null),
      )
      ..add(StringProperty('figure', figure))
      ..add(StringProperty('sub', sub, defaultValue: null))
      ..add(StringProperty('caption', caption, defaultValue: null))
      ..add(StringProperty('captionDetail', captionDetail, defaultValue: null))
      ..add(ObjectFlagProperty<VoidCallback>.has('onDecrease', onDecrease))
      ..add(ObjectFlagProperty<VoidCallback>.has('onIncrease', onIncrease))
      ..add(DiagnosticsProperty<bool>('compact', compact, defaultValue: false));
  }
}

/// The distance between two numbers on a scale that doesn't set one: 1, 2 or 5 times a power of ten, for at most six
/// steps.
double _roundSpan(double range) {
  final want = range / 6;
  final unit = math.pow(10, (math.log(want) / math.ln10).floor()).toDouble();
  for (final k in const [1.0, 2.0, 5.0]) {
    if (k * unit >= want - 1e-9) return k * unit;
  }
  return 10 * unit;
}

class _Say extends StatelessWidget {
  const _Say({required this.say, this.note, this.noteMark});
  final String say;
  final String? note;
  final Widget? noteMark;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          say,
          textAlign: TextAlign.center,
          style: t.textTheme.value.tabular,
        ),
        const SizedBox(height: 2),
        if (note != null)
          noteMark == null
              ? Text(
                  note!,
                  textAlign: TextAlign.center,
                  style: t.textTheme.caption.tabular,
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    noteMark!,
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        note!,
                        textAlign: TextAlign.center,
                        style: t.textTheme.caption.tabular,
                      ),
                    ),
                  ],
                ),
      ],
    );
  }
}

/// A dial for a time that is going on, such as a meeting: how much of it is over and how much is left.
///
/// With [compact] it is small on a phone, with its text beside it.
///
/// ```dart
/// NeumorphicSpanDial(start: '12:30', end: '13:15', elapsed: 35, total: 45, tag: '13:05', figure: '10', unit: 'min left', title: 'A thing that is on now', note: 'A place')
/// ```
class NeumorphicSpanDial extends StatelessWidget {
  /// A dial from [start] to [end].
  const NeumorphicSpanDial({
    super.key,
    this.style,
    required this.start,
    required this.end,
    required this.elapsed,
    required this.total,
    this.tag,
    required this.figure,
    this.unit,
    this.title,
    this.note,
    this.noteMark,
    this.compact = false,
  });

  /// The start as a text, such as "09:00".
  final String start;

  /// The end as a text, such as "10:30".
  final String end;

  /// How much is over, and how much there is in all, in minutes or in another unit.
  final double elapsed, total;

  /// A short text above the number, such as the current time. It has the accent colour.
  final String? tag;

  /// The number in the middle, as a text.
  final String figure;

  /// The text below the number, such as "min left".
  final String? unit;

  /// What the time is for, and a second text, below the dial.
  final String? title, note;

  /// A mark before [note].
  final Widget? noteMark;

  /// Whether it is small on a phone, with its text beside it.
  final bool compact;

  /// The style; it overrides [NeumorphicThemeData.dialStyle]. Uses only `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `depth` and a [NeumorphicReliefStyle].
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) => _instrument(context, _build);

  Widget _build(BuildContext context, TextScaler reader) {
    final t = NeumorphicTheme.of(context);
    final whole = total > 0 ? total : 1.0;
    final gone = elapsed.clamp(0, whole).toDouble();
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    if (compact && !t.desk) {
      // The band's words at the reader's own size, as every part's are; only the small dial's figure keeps the face's
      // limit (otherwise inside the instrument the words would stay at 1.3 while the page round them doubles).
      return _atReader(
        context,
        reader,
        NeumorphicHeroBand(
          style: style,
          object: MediaQuery.withClampedTextScaling(
            maxScaleFactor: _faceTextScale,
            child: NeumorphicMiniDial(
              value: gone,
              min: 0,
              max: whole,
              figure: figure,
              live: true,
              size: 112,
              style: style,
            ),
          ),
          overline: tag,
          title: title ?? figure,
          body: unit == null ? note : '$figure $unit, $start to $end',
        ),
      );
    }
    final large = t.desk;
    return LayoutBuilder(
      builder: (context, box) => _whole(
        context,
        t,
        math.min(
          neumorphicSizeOf(
            look,
            Size.square(large ? 300.0 : 240.0),
          ).shortestSide,
          box.maxWidth,
        ),
        whole,
        gone,
        reader,
      ),
    );
  }

  Widget _whole(
    BuildContext context,
    NeumorphicThemeData t,
    double size,
    double whole,
    double gone,
    TextScaler reader,
  ) {
    final c = t.colors;
    final large = t.desk;
    final flat = NeumorphicFlatScope.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final n = whole <= 120 ? whole.round() : 60;
    final each = whole / n;
    final ticks = <_Tick>[
      for (var m = 0; m <= n; m++)
        (
          deg: -135 + 270 * m / n,
          rank: (m % 15 == 0) ? 2 : (m % 5 == 0 ? 1 : 0),
          on: m * each >= gone,
        ),
    ];
    final tagStyle = (large ? t.textTheme.caption : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w700, color: c.pigmentText)
        .tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final subStyle = (large ? t.textTheme.caption : t.textTheme.micro)
        .copyWith(fontWeight: FontWeight.w600, color: c.textTertiary)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final big =
        (large
                ? t.textTheme.text(
                    64,
                    62,
                    weight: FontWeight.w200,
                    tracking: -.04,
                  )
                : t.textTheme.text(
                    48,
                    48,
                    weight: FontWeight.w200,
                    tracking: -.04,
                  ))
            .copyWith(color: look.foregroundColor);
    final ends = t.textTheme.micro
        .copyWith(fontWeight: FontWeight.w700, color: c.textSecondary)
        .tabular
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    final inline = _dialWordsFit(context, size * .46, size * .46, [
      (tag, tagStyle),
      (figure, big),
      (unit, subStyle),
    ], scaler: reader);
    final readout = _atReader(
      context,
      reader,
      _dialReadout(
        context: context,
        figure: figure,
        figureStyle: big,
        label: tag,
        labelStyle: tagStyle,
        sub: unit,
        subStyle: subStyle,
      ),
    );
    final deg = -135 + 270 * gone / whole;
    final dial = Directionality(
      textDirection: TextDirection.ltr,
      child: neumorphicOwnSize(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _DialPainter(
                  c: c,
                  flat: flat,
                  large: false,
                  ticks: ticks,
                  arcTo: deg,
                  gradFrom: const Offset(60, 330),
                  gradTo: const Offset(330, 160),
                  bead: deg,
                  beadR: 9,
                  elevation: neumorphicElevation(t, look, ofPieces: true),
                ),
              ),
            ),
            if (inline)
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.all(size * .27),
                  child: Center(child: readout),
                ),
              ),
          ],
        ),
      ),
    );
    final stage = Center(
      heightFactor: 1,
      child: SizedBox(
        width: size,
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              dial,
              Positioned(
                left: 0,
                bottom: 0,
                child: Text(start, maxLines: 1, style: ends),
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Text(end, maxLines: 1, style: ends),
              ),
            ],
          ),
        ),
      ),
    );
    final column = NeumorphicColumn(
      gap: large ? 20 : 18,
      children: [
        stage,
        if (!inline) readout,
        if (title != null) _Say(say: title!, note: note, noteMark: noteMark),
      ],
    );
    final room = look.padding(Directionality.of(context));
    return room == null ? column : Padding(padding: room, child: column);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('start', start))
      ..add(StringProperty('end', end))
      ..add(DoubleProperty('elapsed', elapsed))
      ..add(DoubleProperty('total', total))
      ..add(StringProperty('tag', tag, defaultValue: null))
      ..add(StringProperty('figure', figure))
      ..add(StringProperty('unit', unit, defaultValue: null))
      ..add(StringProperty('title', title, defaultValue: null))
      ..add(StringProperty('note', note, defaultValue: null))
      ..add(DiagnosticsProperty<bool>('compact', compact, defaultValue: false));
  }
}

class _MiniPainter extends CustomPainter {
  _MiniPainter(
    this.c,
    this.flat,
    this.to,
    this.tick,
    this.live,
    this.elevation,
  );
  final NeumorphicReliefDepth elevation;
  final NeumorphicColors c;
  final bool flat, live;
  final double to;
  final double? tick;
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 120;
    final mid = s.center(Offset.zero);
    neumorphicPaintPressed(
      canvas,
      neumorphicOval(Offset.zero & s),
      c,
      light: (const Offset(-5, -5), 11),
      dark: (const Offset(5, 5), 11),
      flat: flat,
      elevation: elevation,
    );
    if (flat) {
      canvas.drawOval(Offset.zero & s, neumorphicStrokePaint(c.quiet, 1));
    }
    neumorphicDialArc(
      canvas,
      mid,
      49 * k,
      -135,
      to,
      neumorphicStrokePaint(live ? c.mark : c.textSecondary, 8 * k),
    );
    if (tick != null) {
      canvas.drawLine(
        neumorphicDialPoint(mid.dx, mid.dy, 41.5 * k, tick!),
        neumorphicDialPoint(mid.dx, mid.dy, 56.5 * k, tick!),
        neumorphicStrokePaint(c.text, 2.6 * k),
      );
    }
    final dome = Rect.fromCircle(center: mid, radius: s.width * .31);
    neumorphicPaintRaised(
      canvas,
      neumorphicOval(dome),
      c,
      light: (const Offset(-3, -3), 7),
      lightColor: c.highlightSoft,
      dark: (const Offset(4, 4), 10),
      surface: neumorphicRadialGradient(
        dome,
        c.litAcross(.34),
        .28,
        [c.domeLight, c.domeMid, c.domeDark],
        const [0, .5, 1],
      ),
      flat: flat,
      elevation: elevation,
    );
    if (flat) canvas.drawOval(dome, neumorphicStrokePaint(c.quiet, 1));
  }

  @override
  bool shouldRepaint(_MiniPainter o) =>
      o.c != c ||
      o.flat != flat ||
      o.to != to ||
      o.tick != tick ||
      o.live != live ||
      o.elevation != elevation;
}

/// A small dial that shows a value.
///
/// ```dart
/// NeumorphicMiniDial(value: 21.5, min: 10, max: 30, now: 21, figure: '21.0°', live: true)
/// ```
class NeumorphicMiniDial extends StatelessWidget {
  /// A dial from [min] to [max], at [value].
  const NeumorphicMiniDial({
    super.key,
    this.style,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.now,
    required this.figure,
    this.live = false,
    this.size = 104,
  }) : assert(min < max),
       assert(size > 0);

  /// The value.
  final double value;

  /// The smallest value of the scale.
  final double min;

  /// The largest value of the scale.
  final double max;

  /// A second value to mark on the scale, such as the current one; null marks none.
  final double? now;

  /// The text in the middle.
  final String figure;

  /// Whether it has the accent colour, for something that is on.
  final bool live;

  /// The width and height.
  final double size;

  /// The style; it overrides [NeumorphicThemeData.dialStyle]. Uses only `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `depth` and a [NeumorphicReliefStyle].
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) => _instrument(context, _build);

  Widget _build(BuildContext context, TextScaler reader) {
    final t = NeumorphicTheme.of(context);
    final hi = max > min ? max : min + 1;
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final digits = t.textTheme
        .text(20, 24, weight: FontWeight.w600, tracking: -.01)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.min(
          neumorphicSizeOf(look, Size.square(size)).shortestSide,
          constraints.biggest.shortestSide,
        );
        final inline = _dialWordsFit(context, diameter * .58, diameter * .58, [
          (figure, digits),
        ], scaler: reader);
        // The dial keeps its size at every text size: a figure wider than it
        // takes the width it needs under it, and only one wider than the room
        // scales down to it.
        return Align(
          alignment: AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(
                  dimension: diameter,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: CustomPaint(
                          painter: _MiniPainter(
                            t.colors,
                            NeumorphicFlatScope.of(context),
                            _ang(value, min, hi),
                            now == null ? null : _ang(now!, min, hi),
                            live,
                            neumorphicElevation(t, look, ofPieces: true),
                          ),
                        ),
                      ),
                      if (inline)
                        Padding(
                          padding:
                              look.padding(Directionality.of(context)) ??
                              EdgeInsets.all(diameter * .21),
                          child: Center(
                            child: _atReader(
                              context,
                              reader,
                              _hung(figure, digits, 2),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!inline) ...[
                  const SizedBox(height: 6),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: constraints.maxWidth),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: _atReader(
                        context,
                        reader,
                        _hung(figure, digits, 0),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100))
      ..add(DoubleProperty('now', now, defaultValue: null))
      ..add(StringProperty('figure', figure))
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(DoubleProperty('size', size, defaultValue: 104));
  }
}

/// A gauge: a small dial that shows a value, with a name and a second text below it. Put several into a
/// `NeumorphicGridOf`, directly on the page.
///
/// ```dart
/// NeumorphicGauge(value: 21.5, min: 10, max: 30, now: 21, figure: '21.0°', name: 'A zone', note: 'Rising to 21.5°', noteIcon: Icon(NeumorphicGlyphs.flame), live: true)
/// ```
class NeumorphicGauge extends StatelessWidget {
  /// A gauge from [min] to [max], at [value].
  const NeumorphicGauge({
    super.key,
    this.style,
    this.focusNode,
    this.autofocus = false,
    required this.value,
    this.min = 0,
    this.max = 100,
    this.now,
    required this.figure,
    required this.name,
    this.note,
    this.noteIcon,
    this.live = false,
    this.onPressed,
  }) : assert(min < max);

  /// The value.
  final double value;

  /// The smallest value of the scale.
  final double min;

  /// The largest value of the scale.
  final double max;

  /// A second value to mark on the scale, such as the current one; null marks none.
  final double? now;

  /// The value as a text, in the middle.
  final String figure;

  /// The name below the dial.
  final String name;

  /// A second text below the name.
  final String? note;

  /// An icon before the [note].
  final Widget? noteIcon;

  /// Whether it has the accent colour, for something that is on.
  final bool live;

  /// Called when it is pressed; null for a gauge that can't be pressed.
  final VoidCallback? onPressed;

  /// The focus node; null creates one.
  final FocusNode? focusNode;

  /// Whether it takes the focus when it first appears.
  final bool autofocus;

  /// The style; it overrides [NeumorphicThemeData.dialStyle]. Uses only `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and a [NeumorphicReliefStyle].
  final NeumorphicStyle? style;
  @override
  // Its name and note stand under its small dial and grow with the text in full; the dial holds its own face.
  Widget build(BuildContext context) => _build(context);

  Widget _build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final noteStyle = t.textTheme.micro
        .copyWith(color: live ? c.pigmentText : c.textTertiary)
        .merge(look.textStyle)
        .copyWith(color: look.foregroundColor);
    // Its own width where it is given room (a row, a wrap), so its face and ring hug the dial; a grid cell's tight
    // width still centres it.
    final tile = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          widthFactor: 1,
          heightFactor: 1,
          child: NeumorphicMiniDial(
            value: value,
            min: min,
            max: max,
            now: now,
            figure: figure,
            live: live,
            size: t.desk ? 120 : 104,
            style: style,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          name,
          textAlign: TextAlign.center,
          style: t.textTheme
              .text(14, 18, weight: FontWeight.w700)
              .merge(look.textStyle)
              .copyWith(color: look.foregroundColor),
        ),
        if (note != null) ...[
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                if (noteIcon != null)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(end: 4),
                      child: neumorphicIconSlot(
                        noteIcon,
                        size: look.iconSize ?? 14,
                        color: noteStyle.color,
                      ),
                    ),
                  ),
                TextSpan(text: note),
              ],
            ),
            textAlign: TextAlign.center,
            style: noteStyle,
          ),
        ],
      ],
    );
    // ui_core's gauge: one node for a screen reader, the name and the figure
    // with its note, the scale held between [min] and [max].
    final reading = RawGauge(
      value: value,
      min: min,
      max: max,
      semanticLabel: name,
      semanticValue: note == null ? figure : '$figure, $note',
      builder: (context, gauge) => RawChartBounds(child: tile),
    );
    final room = look.padding(Directionality.of(context));
    final Widget held = room == null
        ? reading
        : Padding(padding: room, child: reading);
    return onPressed == null
        ? held
        : NeumorphicTap(
            focusNode: focusNode,
            autofocus: autofocus,
            onPressed: onPressed,
            semanticLabel: name,
            child: held,
          );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(DoubleProperty('min', min, defaultValue: 0))
      ..add(DoubleProperty('max', max, defaultValue: 100))
      ..add(DoubleProperty('now', now, defaultValue: null))
      ..add(StringProperty('figure', figure))
      ..add(StringProperty('name', name))
      ..add(StringProperty('note', note, defaultValue: null))
      ..add(
        DiagnosticsProperty<Widget>('noteIcon', noteIcon, defaultValue: null),
      )
      ..add(DiagnosticsProperty<bool>('live', live, defaultValue: false))
      ..add(ObjectFlagProperty<VoidCallback>.has('onPressed', onPressed))
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<bool>('autofocus', autofocus, defaultValue: false),
      );
  }
}

class _KnobPainter extends CustomPainter {
  _KnobPainter(this.c, this.flat, this.value, this.elevation);
  final NeumorphicReliefDepth elevation;
  final NeumorphicColors c;
  final bool flat;
  final double value;
  @override
  void paint(Canvas canvas, Size s) {
    final k = s.width / 120;
    final mid = s.center(Offset.zero);
    for (var i = 0; i < 11; i++) {
      final a = -135.0 + 27 * i;
      final on = i / 10 <= value + 1e-9;
      canvas.drawLine(
        neumorphicDialPoint(mid.dx, mid.dy, 52 * k, a),
        neumorphicDialPoint(mid.dx, mid.dy, 57 * k, a),
        neumorphicStrokePaint(on ? c.mark : c.quiet, 2),
      );
    }
    final cap = Rect.fromCircle(center: mid, radius: s.width * .34);
    neumorphicPaintRaised(
      canvas,
      neumorphicOval(cap),
      c,
      light: (const Offset(-3, -3), 7),
      dark: (const Offset(4, 4), 9),
      surface: neumorphicRadialGradient(
        cap,
        c.litAcross(.34),
        .28,
        [c.domeLight, c.domeMid, c.domeDark],
        const [0, .5, 1],
      ),
      flat: flat,
      elevation: elevation,
    );
    if (flat) canvas.drawOval(cap, neumorphicStrokePaint(c.quiet, 1));
    final a = -135 + 270 * value;
    // The pointer stands on the cap, 4 in from its rim: at .3 of the width it straddled the rim, half on the cap.
    final at = neumorphicDialPoint(mid.dx, mid.dy, cap.width / 2 - 3.5 - 4, a);
    canvas.drawCircle(at, 3.5, neumorphicFillPaint(c.mark));
  }

  @override
  bool shouldRepaint(_KnobPainter o) =>
      o.c != c ||
      o.flat != flat ||
      o.value != value ||
      o.elevation != elevation;
}

/// A knob to choose a value from 0 to 1, such as the volume. The user turns it with a drag, a press on its edge or the
/// arrow keys. Without [onChanged] it only shows the value.
///
/// ```dart
/// NeumorphicKnob(value: .38)
/// ```
///
/// ```dart
/// NeumorphicKnob(
///   value: volume,
///   semanticLabel: 'Volume',
///   onChanged: (next) => setState(() => volume = next),
/// )
/// ```
class NeumorphicKnob extends StatelessWidget {
  /// A knob at [value].
  const NeumorphicKnob({
    super.key,
    this.style,
    required this.value,
    this.onChanged,
    this.divisions,
    this.semanticLabel,
    this.semanticFormatter,
    this.onChangeStart,
    this.onChangeEnd,
    this.focusNode,
    this.autofocus = false,
  }) : assert(value >= 0 && value <= 1),
       assert(divisions == null || divisions > 0);

  /// The value, from 0 to 1.
  final double value;

  /// Called when it is turned; null only shows the value.
  final ValueChanged<double>? onChanged;

  /// The number of steps; null turns it in hundredths.
  final int? divisions;

  /// The name for a screen reader.
  final String? semanticLabel;

  /// Writes a value for a screen reader; null reads a percentage.
  final String Function(double value)? semanticFormatter;

  /// Called with the value when a drag or a key begins to turn it.
  final ValueChanged<double>? onChangeStart;

  /// Called with the value when a drag or a key has turned it.
  final ValueChanged<double>? onChangeEnd;

  /// {@macro design.focusNode}
  final FocusNode? focusNode;

  /// {@macro design.autofocus}
  final bool autofocus;

  /// The style; it overrides [NeumorphicThemeData.dialStyle]. Uses only `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth` and a [NeumorphicReliefStyle].
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final c = t.colors;
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    final knob = neumorphicSizeOf(look, const Size.square(76));
    Widget face(double shown, Set<WidgetState> states) => SizedBox.fromSize(
      size: knob,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: CustomPaint(
          painter: _KnobPainter(
            c,
            NeumorphicFlatScope.of(context),
            shown.clamp(0, 1).toDouble(),
            neumorphicElevation(t, look, ofPieces: true),
          ),
          foregroundPainter:
              states.contains(WidgetState.focused) ||
                  states.contains(WidgetState.hovered)
              ? _KnobLift(
                  c,
                  neumorphicElevation(t, look),
                  pointer: !states.contains(WidgetState.focused),
                )
              : null,
        ),
      ),
    );
    // Off, it is still heard as a slider at its value, without its steps.
    // The knob keeps its own size: a stretching parent places it at its
    // start rather than spreading the dial's hit area.
    final divisions = this.divisions;
    return neumorphicOwnSize(
      width: knob.width,
      height: knob.height,
      child: RawDialPicker(
        value: value,
        onChanged: onChanged,
        // A stepped knob stops on its divisions; a free one on hundredths.
        step: divisions == null ? .01 : 1 / divisions,
        max: 1,
        pageStep: divisions == null ? .1 : null,
        // It turns clockwise either way round, as the ticks light.
        matchTextDirection: false,
        tickCount: 10,
        format: (v, _) =>
            semanticFormatter?.call(v) ??
            RawWidgetsLocalizations.of(context).formatPercent(v),
        semanticLabel: semanticLabel,
        onChangeStart: onChangeStart,
        onChangeEnd: onChangeEnd,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, dial) => face(dial.value, dial.states),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(
        ObjectFlagProperty<ValueChanged<double>>.has('onChanged', onChanged),
      )
      ..add(IntProperty('divisions', divisions, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        ObjectFlagProperty<String Function(double)>.has(
          'semanticFormatter',
          semanticFormatter,
        ),
      )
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
      ..add(
        DiagnosticsProperty<FocusNode>(
          'focusNode',
          focusNode,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('autofocus', value: autofocus, ifTrue: 'autofocus'));
  }
}

// The knob's cap rising: lifted for the keyboard's focus, a little swell under
// the pointer, as a slider's thumb.
class _KnobLift extends CustomPainter {
  _KnobLift(this.c, this.elevation, {required this.pointer});
  final NeumorphicColors c;
  final NeumorphicReliefDepth elevation;
  final bool pointer;

  @override
  void paint(Canvas canvas, Size s) {
    final cap = Path()
      ..addOval(
        Rect.fromCircle(center: s.center(Offset.zero), radius: s.width * .34),
      );
    if (pointer) {
      neumorphicPaintHoverSwell(
        canvas,
        cap,
        c,
        reach: .6,
        elevation: elevation,
      );
    } else {
      neumorphicPaintFocusLift(canvas, cap, c, reach: .6, elevation: elevation);
    }
  }

  @override
  bool shouldRepaint(_KnobLift o) =>
      o.c != c || o.elevation != elevation || o.pointer != pointer;
}

/// A knob that shows a value, with its label and the value as a text beside it.
///
/// ```dart
/// NeumorphicKnobRow(value: .38, label: 'Level', figure: '38%')
/// ```
class NeumorphicKnobRow extends StatelessWidget {
  /// A row called [label].
  const NeumorphicKnobRow({
    super.key,
    this.style,
    required this.value,
    required this.label,
    required this.figure,
  }) : assert(value >= 0 && value <= 1);

  /// The value, from 0 to 1.
  final double value;

  /// The label.
  final String label;

  /// The value as a text.
  final String figure;

  /// The style; it overrides [NeumorphicThemeData.dialStyle]. Uses only `foregroundColor`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `depth` and a [NeumorphicReliefStyle].
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.dialStyle,
    ], NeumorphicStatesScope.of(context));
    return NeumorphicFitRow(
      fill: 1,
      gap: NeumorphicTheme.of(context).desk ? 12 : 10,
      shrink: true,
      children: [
        NeumorphicKnob(value: value, style: style),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: t.textTheme.micro
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
            Text(
              figure,
              style: t.textTheme.value.tabular
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(DoubleProperty('value', value))
      ..add(StringProperty('label', label))
      ..add(StringProperty('figure', figure));
  }
}

/// A small dial or picture with a text beside it, for the top of a page on a phone.
///
/// ```dart
/// NeumorphicHeroBand(object: NeumorphicMiniDial(value: 40, figure: '40'), overline: 'Now', title: 'A title', body: 'A line about it')
/// ```
class NeumorphicHeroBand extends StatelessWidget {
  /// A band with [object] and [title].
  const NeumorphicHeroBand({
    super.key,
    this.style,
    required this.object,
    required this.title,
    this.overline,
    this.body,
    this.trailing,
  });

  /// The dial, the picture or another widget.
  final Widget object;

  /// The title.
  final String title;

  /// A small text above the title.
  final String? overline;

  /// A text below the title.
  final String? body;

  /// A widget below the text, such as a button.
  final Widget? trailing;

  /// The style; it overrides [NeumorphicThemeData.heroStyle]. Uses only `foregroundColor`, `padding`, `minimumSize`,
  /// `maximumSize`, `fixedSize`, `textStyle`, `depth` and a [NeumorphicReliefStyle].
  final NeumorphicStyle? style;
  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    final look = neumorphicStyleOf([
      style,
      t.heroStyle,
    ], NeumorphicStatesScope.of(context));
    final band = ConstrainedBox(
      constraints: neumorphicSizeConstraints(
        look,
        const BoxConstraints(minHeight: 120),
      ),
      child: NeumorphicBeside(
        object: object,
        gap: 18,
        minTextWidth: 130,
        maxObject: .5,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (overline != null)
              Text(
                overline!,
                style: t.textTheme.micro
                    .copyWith(
                      fontWeight: FontWeight.w700,
                      color: t.colors.pigmentText,
                    )
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
            Text(
              title,
              style: t.textTheme.value
                  .merge(look.textStyle)
                  .copyWith(color: look.foregroundColor),
            ),
            if (body != null)
              Text(
                body!,
                style: t.textTheme.caption.tabular
                    .merge(look.textStyle)
                    .copyWith(color: look.foregroundColor),
              ),
            if (trailing != null) ...[const SizedBox(height: 10), trailing!],
          ],
        ),
      ),
    );
    final room = look.padding(Directionality.of(context));
    return room == null ? band : Padding(padding: room, child: band);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<NeumorphicStyle>('style', style, defaultValue: null),
    );
    properties
      ..add(StringProperty('title', title))
      ..add(StringProperty('overline', overline, defaultValue: null))
      ..add(StringProperty('body', body, defaultValue: null));
  }
}

/// The space between two round buttons, so that their surfaces are 10 apart.
double _pairGap(BuildContext context) {
  final face = NeumorphicTheme.of(context).density.height(44);
  final box = math.max(
    math.max(NeumorphicChromeMetrics.targetOf(context).width, face),
    NeumorphicChromeMetrics.lineOf(context),
  );
  return math.max(0, 10 - 2 * (box - face));
}

/// The left or the right side, also in a right-to-left language, because a dial isn't mirrored.
AlignmentDirectional _left(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? AlignmentDirectional.centerEnd
    : AlignmentDirectional.centerStart;
AlignmentDirectional _right(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl
    ? AlignmentDirectional.centerStart
    : AlignmentDirectional.centerEnd;
