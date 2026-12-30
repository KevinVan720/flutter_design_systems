import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The line between a name and its value.
enum LedgerLeaderStyle {
  /// Dots.
  dots,

  /// Short dashes.
  dashes,

  /// A solid line.
  rule,

  /// None.
  none,
}

/// The line between a name and its value, for [LedgerMarks.leader].
///
/// ```dart
/// LedgerLeader(style: LedgerLeaderStyle.dashes, pitch: 6)
/// ```
@immutable
class LedgerLeader with Diagnosticable {
  /// A line in [style].
  const LedgerLeader({
    this.style = LedgerLeaderStyle.dots,
    this.pitch = 5,
    this.weight = 1.7,
  });

  /// Dots, 5 apart. Ledger's own.
  static const LedgerLeader dots = LedgerLeader();

  /// Dashes, 3 long and 6 apart.
  static const LedgerLeader dashes = LedgerLeader(
    style: LedgerLeaderStyle.dashes,
    pitch: 6,
    weight: 1,
  );

  /// A solid line, 1 thick.
  static const LedgerLeader rule = LedgerLeader(
    style: LedgerLeaderStyle.rule,
    weight: 1,
  );

  /// No line.
  static const LedgerLeader none = LedgerLeader(style: LedgerLeaderStyle.none);

  /// Whether it is dots, dashes or a solid line.
  final LedgerLeaderStyle style;

  /// From the start of one dot or dash to the start of the next.
  final double pitch;

  /// How thick the line is, or how wide a dot.
  final double weight;

  /// Paints the line across the middle of [size].
  void paint(Canvas canvas, Size size, Color color) {
    if (style == LedgerLeaderStyle.none || size.width <= 0) return;
    final mid = size.height / 2;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    switch (style) {
      case LedgerLeaderStyle.dots:
        // A dot solid to its radius and faded out .3 past it, as Chrome
        // draws Ledger's radial-gradient dots.
        final r = weight / 2;
        final fade = r + .3;
        final clear = color.withValues(alpha: 0);
        final step = math.max(pitch, weight);
        for (var x = math.max(mid, fade); x - fade < size.width; x += step) {
          final centre = Offset(x, mid);
          canvas.drawCircle(
            centre,
            fade,
            Paint()
              ..shader = RadialGradient(
                colors: [color, color, clear],
                stops: [0, r / fade, 1],
              ).createShader(Rect.fromCircle(center: centre, radius: fade)),
          );
        }
      case LedgerLeaderStyle.dashes:
        final paint = Paint()..color = color;
        final step = math.max(pitch, 2 * weight);
        final dash = step / 2;
        for (var x = 0.0; x < size.width; x += step) {
          canvas.drawRect(
            Rect.fromLTWH(
              x,
              mid - weight / 2,
              math.min(dash, size.width - x),
              weight,
            ),
            paint,
          );
        }
      case LedgerLeaderStyle.rule:
        canvas.drawRect(
          Rect.fromLTWH(0, mid - weight / 2, size.width, weight),
          Paint()..color = color,
        );
      case LedgerLeaderStyle.none:
        break;
    }
    canvas.restore();
  }

  /// A copy with the given values replaced.
  LedgerLeader copyWith({
    LedgerLeaderStyle? style,
    double? pitch,
    double? weight,
  }) => LedgerLeader(
    style: style ?? this.style,
    pitch: pitch ?? this.pitch,
    weight: weight ?? this.weight,
  );

  /// Between [a] and [b] at [t]; [style] changes halfway.
  static LedgerLeader lerp(LedgerLeader a, LedgerLeader b, double t) =>
      identical(a, b)
      ? a
      : LedgerLeader(
          style: t < .5 ? a.style : b.style,
          pitch: lerpDouble(a.pitch, b.pitch, t)!,
          weight: lerpDouble(a.weight, b.weight, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is LedgerLeader &&
      other.style == style &&
      other.pitch == pitch &&
      other.weight == weight;

  @override
  int get hashCode => Object.hash(style, pitch, weight);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerLeaderStyle>('style', style))
      ..add(DoubleProperty('pitch', pitch))
      ..add(DoubleProperty('weight', weight));
  }
}

/// The line above a total.
enum LedgerTotalRule {
  /// Two lines. Ledger's own.
  double,

  /// One line.
  single,

  /// None.
  none,
}

/// The lines around a total and in a page's margin, for [LedgerMarks.rules].
///
/// ```dart
/// LedgerRules(underlineTotals: true, margin: true)
/// ```
@immutable
class LedgerRules with Diagnosticable {
  /// Lines above a total, and none in the margin.
  const LedgerRules({
    this.totals = LedgerTotalRule.double,
    this.underlineTotals = false,
    this.margin = false,
  });

  /// The line above a total.
  final LedgerTotalRule totals;

  /// Whether the amount of a total is underlined twice.
  final bool underlineTotals;

  /// Whether a page has a red double line along its start.
  final bool margin;

  /// A copy with the given values replaced.
  LedgerRules copyWith({
    LedgerTotalRule? totals,
    bool? underlineTotals,
    bool? margin,
  }) => LedgerRules(
    totals: totals ?? this.totals,
    underlineTotals: underlineTotals ?? this.underlineTotals,
    margin: margin ?? this.margin,
  );

  /// [a] in the first half of [t], [b] in the second.
  static LedgerRules lerp(LedgerRules a, LedgerRules b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is LedgerRules &&
      other.totals == totals &&
      other.underlineTotals == underlineTotals &&
      other.margin == margin;

  @override
  int get hashCode => Object.hash(totals, underlineTotals, margin);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerTotalRule>('totals', totals))
      ..add(
        FlagProperty(
          'underlineTotals',
          value: underlineTotals,
          ifTrue: 'totals underlined',
        ),
      )
      ..add(FlagProperty('margin', value: margin, ifTrue: 'margin rule'));
  }
}

/// The pattern of a page's background.
enum LedgerPaperGrain {
  /// None. Ledger's own.
  plain,

  /// Fine lines close together, as in laid paper.
  laid,

  /// A faint line every 24.
  feint,

  /// A faint grid every 16.
  quadrille,
}

/// The engraved pattern of a watermark, a receipt and a bank card.
enum LedgerGuillocheForm {
  /// A rosette. Ledger's own.
  rosette,

  /// Waves, as on the border of a banknote.
  wave,

  /// Rings.
  lathe,
}

/// The background of a page and its engraved pattern, for [LedgerMarks.paper].
///
/// ```dart
/// LedgerPaper(grain: LedgerPaperGrain.laid, guilloche: LedgerGuillocheForm.wave)
/// ```
@immutable
class LedgerPaper with Diagnosticable {
  /// A plain background with a rosette as its watermark.
  const LedgerPaper({
    this.grain = LedgerPaperGrain.plain,
    this.guilloche = LedgerGuillocheForm.rosette,
    this.watermark = true,
  });

  /// The pattern of a page's background.
  final LedgerPaperGrain grain;

  /// The engraved pattern, wherever there is one.
  final LedgerGuillocheForm guilloche;

  /// Whether a [LedgerWatermark] is shown.
  final bool watermark;

  /// A copy with the given values replaced.
  LedgerPaper copyWith({
    LedgerPaperGrain? grain,
    LedgerGuillocheForm? guilloche,
    bool? watermark,
  }) => LedgerPaper(
    grain: grain ?? this.grain,
    guilloche: guilloche ?? this.guilloche,
    watermark: watermark ?? this.watermark,
  );

  /// [a] in the first half of [t], [b] in the second.
  static LedgerPaper lerp(LedgerPaper a, LedgerPaper b, double t) =>
      t < .5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is LedgerPaper &&
      other.grain == grain &&
      other.guilloche == guilloche &&
      other.watermark == watermark;

  @override
  int get hashCode => Object.hash(grain, guilloche, watermark);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerPaperGrain>('grain', grain))
      ..add(EnumProperty<LedgerGuillocheForm>('guilloche', guilloche))
      ..add(
        FlagProperty('watermark', value: watermark, ifFalse: 'no watermark'),
      );
  }
}

/// The outline of a [LedgerSeal].
enum LedgerStampShape {
  /// A circle. Ledger's own.
  round(1),

  /// An oval, wider than high.
  oval(1.32),

  /// A box with its corners cut off.
  box(1.4),

  /// A circle with a scalloped edge.
  rosette(1);

  const LedgerStampShape(this.aspect);

  /// Its width divided by its height.
  final double aspect;
}

/// The outline, colour, wear and angle of every [LedgerSeal], for [LedgerMarks.stamp].
///
/// ```dart
/// LedgerStamp(shape: LedgerStampShape.oval, wear: .4, tilt: 0)
/// ```
@immutable
class LedgerStamp with Diagnosticable {
  /// A stamp, round and without wear if nothing is given.
  const LedgerStamp({
    this.shape = LedgerStampShape.round,
    this.color,
    this.wear = 0,
    this.tilt,
  });

  /// Its outline.
  final LedgerStampShape shape;

  /// Its colour; null takes the seal's own, which says what the seal means.
  final Color? color;

  /// How worn it looks, from 0 for not at all to 1.
  final double wear;

  /// Its angle in degrees; null takes the seal's own.
  final double? tilt;

  /// A copy with the given values replaced.
  LedgerStamp copyWith({
    LedgerStampShape? shape,
    Color? color,
    double? wear,
    double? tilt,
  }) => LedgerStamp(
    shape: shape ?? this.shape,
    color: color ?? this.color,
    wear: wear ?? this.wear,
    tilt: tilt ?? this.tilt,
  );

  /// Between [a] and [b] at [t]; [shape] changes halfway.
  static LedgerStamp lerp(LedgerStamp a, LedgerStamp b, double t) =>
      identical(a, b)
      ? a
      : LedgerStamp(
          shape: t < .5 ? a.shape : b.shape,
          color: Color.lerp(a.color, b.color, t),
          wear: lerpDouble(a.wear, b.wear, t)!,
          tilt: a.tilt == null || b.tilt == null
              ? (t < .5 ? a.tilt : b.tilt)
              : lerpDouble(a.tilt, b.tilt, t),
        );

  @override
  bool operator ==(Object other) =>
      other is LedgerStamp &&
      other.shape == shape &&
      other.color == color &&
      other.wear == wear &&
      other.tilt == tilt;

  @override
  int get hashCode => Object.hash(shape, color, wear, tilt);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<LedgerStampShape>('shape', shape))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('wear', wear, defaultValue: 0.0))
      ..add(DoubleProperty('tilt', tilt, defaultValue: null));
  }
}

/// The edge where a receipt or a ticket would be torn.
enum LedgerSlipEdge {
  /// Punched holes. Ledger's own.
  perforated,

  /// A torn edge.
  torn,

  /// A zigzag.
  pinked,

  /// Soft waves.
  deckle,

  /// A solid line.
  straight,
}

/// What makes a Ledger app look like a bank book, for [LedgerThemeData.marks]: the line between a name and its value,
/// the lines around totals, the background, the stamp and the torn edge.
///
/// ```dart
/// LedgerThemeData.light().copyWith(marks: const LedgerMarks(leader: LedgerLeader.dashes, slipEdge: LedgerSlipEdge.pinked))
/// ```
@immutable
class LedgerMarks with Diagnosticable {
  /// Ledger's own, where nothing else is given.
  const LedgerMarks({
    this.leader = LedgerLeader.dots,
    this.rules = const LedgerRules(),
    this.paper = const LedgerPaper(),
    this.stamp = const LedgerStamp(),
    this.slipEdge = LedgerSlipEdge.perforated,
  });

  /// Ledger's own: dots, two lines above a total, a rosette as the watermark, a round stamp and punched holes.
  static const LedgerMarks bankBook = LedgerMarks();

  /// The line between a name and its value.
  final LedgerLeader leader;

  /// The lines around a total and in a page's margin.
  final LedgerRules rules;

  /// The background of a page and its engraved pattern.
  final LedgerPaper paper;

  /// The stamp of every [LedgerSeal].
  final LedgerStamp stamp;

  /// The edge where a receipt or a ticket would be torn.
  final LedgerSlipEdge slipEdge;

  /// A copy with the given values replaced.
  LedgerMarks copyWith({
    LedgerLeader? leader,
    LedgerRules? rules,
    LedgerPaper? paper,
    LedgerStamp? stamp,
    LedgerSlipEdge? slipEdge,
  }) => LedgerMarks(
    leader: leader ?? this.leader,
    rules: rules ?? this.rules,
    paper: paper ?? this.paper,
    stamp: stamp ?? this.stamp,
    slipEdge: slipEdge ?? this.slipEdge,
  );

  /// Between [a] and [b] at [t].
  static LedgerMarks lerp(LedgerMarks a, LedgerMarks b, double t) =>
      identical(a, b)
      ? a
      : LedgerMarks(
          leader: LedgerLeader.lerp(a.leader, b.leader, t),
          rules: LedgerRules.lerp(a.rules, b.rules, t),
          paper: LedgerPaper.lerp(a.paper, b.paper, t),
          stamp: LedgerStamp.lerp(a.stamp, b.stamp, t),
          slipEdge: t < .5 ? a.slipEdge : b.slipEdge,
        );

  @override
  bool operator ==(Object other) =>
      other is LedgerMarks &&
      other.leader == leader &&
      other.rules == rules &&
      other.paper == paper &&
      other.stamp == stamp &&
      other.slipEdge == slipEdge;

  @override
  int get hashCode => Object.hash(leader, rules, paper, stamp, slipEdge);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LedgerLeader>('leader', leader))
      ..add(DiagnosticsProperty<LedgerRules>('rules', rules))
      ..add(DiagnosticsProperty<LedgerPaper>('paper', paper))
      ..add(DiagnosticsProperty<LedgerStamp>('stamp', stamp))
      ..add(EnumProperty<LedgerSlipEdge>('slipEdge', slipEdge));
  }
}
