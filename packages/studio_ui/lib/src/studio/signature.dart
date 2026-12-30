/// The options for how Studio looks: the metal, the displays, the knobs, the buttons, the labels and the lights. Each
/// is a value of [StudioThemeData] with some ready ones to choose from.
library;

import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';

/// The texture of a panel.
enum StudioGrain {
  /// A smooth surface.
  none,

  /// Fine lines along the surface, as on brushed aluminium. The default.
  brushed,

  /// Fine dots, as on blasted or powder-coated metal.
  stipple,
}

/// What the panels are made of: their texture, how bright their top edge is, and wood at both ends.
///
/// ```dart
/// StudioPanelMaterial.powderCoat.copyWith(cheeks: StudioPanelMaterial.walnut)
/// ```
@immutable
class StudioPanelMaterial with Diagnosticable {
  /// A material of your own.
  const StudioPanelMaterial({
    this.grain = StudioGrain.brushed,
    this.grainStrength = 1,
    this.sheen = 1,
    this.cheeks,
    this.cheekWidth = 16,
  });

  /// Brushed aluminium, the default.
  static const brushed = StudioPanelMaterial();

  /// Anodised metal, with a faint texture and sharp edges.
  static const anodised = StudioPanelMaterial(grainStrength: 0.35, sheen: 1.6);

  /// Blasted metal, with fine dots and soft edges.
  static const beadBlasted = StudioPanelMaterial(
    grain: StudioGrain.stipple,
    grainStrength: 0.8,
    sheen: 0.7,
  );

  /// Matt plastic, without texture and with faint edges.
  static const mattePlastic = StudioPanelMaterial(
    grain: StudioGrain.none,
    sheen: 0.35,
  );

  /// Powder-coated metal, with larger dots and soft edges.
  static const powderCoat = StudioPanelMaterial(
    grain: StudioGrain.stipple,
    grainStrength: 1.5,
    sheen: 0.55,
  );

  /// Walnut, for [cheeks].
  static const Color walnut = Color(0xFF5C3A22);

  /// Teak, for [cheeks].
  static const Color teak = Color(0xFF8A5A33);

  /// The texture of the surfaces.
  final StudioGrain grain;

  /// How strong the texture is. It is multiplied with [StudioThemeData.textureStrength]; 1 is the default.
  final double grainStrength;

  /// How bright the top edge of a panel is: 1 is the default, 0 is none.
  final double sheen;

  /// The colour of the wood at both ends of a panel; null has none.
  final Color? cheeks;

  /// The width of the wood at each end.
  final double cheekWidth;

  /// A copy with the given values replaced.
  StudioPanelMaterial copyWith({
    StudioGrain? grain,
    double? grainStrength,
    double? sheen,
    Color? cheeks,
    double? cheekWidth,
  }) => StudioPanelMaterial(
    grain: grain ?? this.grain,
    grainStrength: grainStrength ?? this.grainStrength,
    sheen: sheen ?? this.sheen,
    cheeks: cheeks ?? this.cheeks,
    cheekWidth: cheekWidth ?? this.cheekWidth,
  );

  /// The material between [a] and [b] at [t]. The texture and the wood change half way.
  static StudioPanelMaterial lerp(
    StudioPanelMaterial a,
    StudioPanelMaterial b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return StudioPanelMaterial(
      grain: t < 0.5 ? a.grain : b.grain,
      grainStrength: lerpDouble(a.grainStrength, b.grainStrength, t)!,
      sheen: lerpDouble(a.sheen, b.sheen, t)!,
      cheeks: t < 0.5 ? a.cheeks : b.cheeks,
      cheekWidth: lerpDouble(a.cheekWidth, b.cheekWidth, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioPanelMaterial &&
      other.grain == grain &&
      other.grainStrength == grainStrength &&
      other.sheen == sheen &&
      other.cheeks == cheeks &&
      other.cheekWidth == cheekWidth;

  @override
  int get hashCode =>
      Object.hash(grain, grainStrength, sheen, cheeks, cheekWidth);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<StudioGrain>('grain', grain))
      ..add(DoubleProperty('grainStrength', grainStrength, defaultValue: 1))
      ..add(DoubleProperty('sheen', sheen, defaultValue: 1))
      ..add(ColorProperty('cheeks', cheeks, defaultValue: null));
  }
}

/// How a readout draws its numbers.
enum StudioFigures {
  /// In the theme's font. The default.
  face,

  /// As on a display with seven segments, where the segments that are off show faintly. Characters that can't be made
  /// of segments are in the theme's font.
  segments,
}

/// The display behind a readout, a meter, a lit tag and a tooltip: its glass, and the colour and glow of its numbers.
/// What is null keeps the theme's colours.
///
/// ```dart
/// StudioDisplayTech.vfd.copyWith(color: const Color(0xFFFFB347))
/// ```
@immutable
class StudioDisplayTech with Diagnosticable {
  /// A display of your own.
  const StudioDisplayTech({
    this.glassTone,
    this.glassLow,
    this.color,
    this.unlitColor,
    this.glow = 1,
    this.figures = StudioFigures.face,
  });

  /// Glass in the theme's colours: dark in dark mode, lit from behind in light mode. The default.
  static const glass = StudioDisplayTech();

  /// A liquid crystal display: grey-green glass and dark numbers without a glow.
  static const lcd = StudioDisplayTech(
    glassTone: Color(0xFFB4BE9F),
    glassLow: Color(0xFF9DA888),
    color: Color(0xFF1E2519),
    unlitColor: Color(0x161E2519),
    glow: 0,
    figures: StudioFigures.segments,
  );

  /// A vacuum fluorescent display: nearly black glass and glowing cyan numbers.
  static const vfd = StudioDisplayTech(
    glassTone: Color(0xFF0A1012),
    glassLow: Color(0xFF040708),
    color: Color(0xFF72F2DF),
    unlitColor: Color(0x1472F2DF),
    glow: 1.5,
  );

  /// An LED display: dark red glass and glowing red segments.
  static const ledSegment = StudioDisplayTech(
    glassTone: Color(0xFF1C0705),
    glassLow: Color(0xFF0F0302),
    color: Color(0xFFFF4130),
    unlitColor: Color(0x22FF4130),
    glow: 1.2,
    figures: StudioFigures.segments,
  );

  /// An OLED display: black glass and white numbers without a glow.
  static const oled = StudioDisplayTech(
    glassTone: Color(0xFF000000),
    glassLow: Color(0xFF000000),
    color: Color(0xFFF2F2F2),
    unlitColor: Color(0x00000000),
    glow: 0,
  );

  /// The colour of the glass at the top; null uses the theme's.
  final Color? glassTone;

  /// The colour of the glass at the bottom; null uses [glassTone].
  final Color? glassLow;

  /// The colour of the numbers; null uses the theme's.
  final Color? color;

  /// The colour of the segments that are off, also in a meter; null uses [color], very faint.
  final Color? unlitColor;

  /// How strong the numbers glow on dark glass: 1 is the default, 0 is none.
  final double glow;

  /// How the numbers are drawn.
  final StudioFigures figures;

  /// The colour of the segments that are off, with [colors].
  Color unlitOn(StudioColors colors) =>
      unlitColor ?? colors.readoutLit.withValues(alpha: 0.1);

  /// A copy with the given values replaced.
  StudioDisplayTech copyWith({
    Color? glassTone,
    Color? glassLow,
    Color? color,
    Color? unlitColor,
    double? glow,
    StudioFigures? figures,
  }) => StudioDisplayTech(
    glassTone: glassTone ?? this.glassTone,
    glassLow: glassLow ?? this.glassLow,
    color: color ?? this.color,
    unlitColor: unlitColor ?? this.unlitColor,
    glow: glow ?? this.glow,
    figures: figures ?? this.figures,
  );

  /// The display between [a] and [b] at [t].
  static StudioDisplayTech lerp(
    StudioDisplayTech a,
    StudioDisplayTech b,
    double t,
  ) {
    if (identical(a, b)) return a;
    return StudioDisplayTech(
      glassTone: Color.lerp(a.glassTone, b.glassTone, t),
      glassLow: Color.lerp(a.glassLow, b.glassLow, t),
      color: Color.lerp(a.color, b.color, t),
      unlitColor: Color.lerp(a.unlitColor, b.unlitColor, t),
      glow: lerpDouble(a.glow, b.glow, t)!,
      figures: t < 0.5 ? a.figures : b.figures,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioDisplayTech &&
      other.glassTone == glassTone &&
      other.glassLow == glassLow &&
      other.color == color &&
      other.unlitColor == unlitColor &&
      other.glow == glow &&
      other.figures == figures;

  @override
  int get hashCode =>
      Object.hash(glassTone, glassLow, color, unlitColor, glow, figures);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('glassTone', glassTone, defaultValue: null))
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('glow', glow, defaultValue: 1))
      ..add(EnumProperty<StudioFigures>('figures', figures));
  }
}

/// The mark on a knob that shows where it points.
enum StudioKnobPointer {
  /// A line from near the middle to the edge. The default.
  line,

  /// A dot near the edge.
  dot,

  /// A short line at the edge.
  notch,
}

/// The shape of a knob: its grip, its outline, its mark and its base.
///
/// ```dart
/// StudioKnobForm.knurled.copyWith(pointer: StudioKnobPointer.dot)
/// ```
@immutable
class StudioKnobForm with Diagnosticable {
  /// A knob of your own.
  const StudioKnobForm({
    this.ridges = 36,
    this.ridgeDepth = 3,
    this.flutes = 0,
    this.pointer = StudioKnobPointer.line,
    this.skirt = false,
    this.bar = false,
    this.capInset = 5,
  });

  /// Fine ridges round a smooth top, with a line as the mark. The default.
  static const standard = StudioKnobForm();

  /// Smooth, without ridges.
  static const smooth = StudioKnobForm(ridges: 0, capInset: 2);

  /// Deep ridges round a small top.
  static const knurled = StudioKnobForm(ridges: 60, ridgeDepth: 6, capInset: 8);

  /// A wavy outline that fits the fingers.
  static const fluted = StudioKnobForm(ridges: 0, flutes: 9, capInset: 6);

  /// A bar over a round base, as on old amplifiers.
  static const chickenHead = StudioKnobForm(ridges: 0, bar: true);

  /// A wide base with a scale, under a top with ridges.
  static const skirted = StudioKnobForm(
    ridges: 24,
    ridgeDepth: 2,
    skirt: true,
    pointer: StudioKnobPointer.notch,
  );

  /// A low knob with a dot as the mark.
  static const encoder = StudioKnobForm(
    ridges: 0,
    pointer: StudioKnobPointer.dot,
    capInset: 3,
  );

  /// How many ridges it has; 0 has none.
  final int ridges;

  /// How deep the ridges are.
  final double ridgeDepth;

  /// How many waves the outline has; 0 is round.
  final int flutes;

  /// The mark that shows where it points.
  final StudioKnobPointer pointer;

  /// Whether it has a wide base with a scale.
  final bool skirt;

  /// Whether the top is a bar over a round base.
  final bool bar;

  /// The distance from the edge to the top.
  final double capInset;

  /// A copy with the given values replaced.
  StudioKnobForm copyWith({
    int? ridges,
    double? ridgeDepth,
    int? flutes,
    StudioKnobPointer? pointer,
    bool? skirt,
    bool? bar,
    double? capInset,
  }) => StudioKnobForm(
    ridges: ridges ?? this.ridges,
    ridgeDepth: ridgeDepth ?? this.ridgeDepth,
    flutes: flutes ?? this.flutes,
    pointer: pointer ?? this.pointer,
    skirt: skirt ?? this.skirt,
    bar: bar ?? this.bar,
    capInset: capInset ?? this.capInset,
  );

  /// [a] in the first half and [b] in the second, as shapes don't blend.
  static StudioKnobForm lerp(StudioKnobForm a, StudioKnobForm b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is StudioKnobForm &&
      other.ridges == ridges &&
      other.ridgeDepth == ridgeDepth &&
      other.flutes == flutes &&
      other.pointer == pointer &&
      other.skirt == skirt &&
      other.bar == bar &&
      other.capInset == capInset;

  @override
  int get hashCode =>
      Object.hash(ridges, ridgeDepth, flutes, pointer, skirt, bar, capInset);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('ridges', ridges))
      ..add(IntProperty('flutes', flutes, defaultValue: 0))
      ..add(EnumProperty<StudioKnobPointer>('pointer', pointer))
      ..add(FlagProperty('skirt', value: skirt, ifTrue: 'skirt'))
      ..add(FlagProperty('bar', value: bar, ifTrue: 'chicken-head bar'));
  }
}

/// The shape of a button: how far it goes down, how bright its edge is and how its surface looks. All raised buttons
/// use it, also those in a group and floating ones.
///
/// ```dart
/// StudioKeyForm.mechanical.copyWith(travel: 1.5)
/// ```
@immutable
class StudioKeyForm with Diagnosticable {
  /// A button of your own.
  const StudioKeyForm({
    this.travel = 1,
    this.height = 1,
    this.sheen = 1,
    this.skirt = 0,
    this.matte = false,
    this.dome = 0,
    this.printed = false,
  });

  /// A hard plastic button. The default.
  static const cap = StudioKeyForm();

  /// A rubber button that goes down far, with a soft, matt dome.
  static const rubberPad = StudioKeyForm(
    travel: 1.6,
    height: 1.2,
    sheen: 0.3,
    matte: true,
    dome: 1,
  );

  /// A flat button of foil that hardly goes down, matt and with a printed frame.
  static const membrane = StudioKeyForm(
    travel: 0.3,
    height: 0.3,
    sheen: 0.5,
    matte: true,
    printed: true,
  );

  /// A button as on a mechanical keyboard: it goes down far, and its top stands in from sloping sides.
  static const mechanical = StudioKeyForm(
    travel: 1.3,
    height: 1.2,
    sheen: 1.3,
    skirt: 4,
  );

  /// How far it goes down when pressed, as a multiple of the default.
  final double travel;

  /// How far it stands out, which its shadow shows, as a multiple of the default.
  final double height;

  /// How bright its top edge is; 1 is the default.
  final double sheen;

  /// How far the top stands in from the sides, as on a mechanical keyboard; 0 shows no sides.
  final double skirt;

  /// Whether its surface is matt.
  final bool matte;

  /// How round its surface is: 0 is flat, 1 a full dome.
  final double dome;

  /// Whether a frame is printed round its surface.
  final bool printed;

  /// A copy with the given values replaced.
  StudioKeyForm copyWith({
    double? travel,
    double? height,
    double? sheen,
    double? skirt,
    bool? matte,
    double? dome,
    bool? printed,
  }) => StudioKeyForm(
    travel: travel ?? this.travel,
    height: height ?? this.height,
    sheen: sheen ?? this.sheen,
    skirt: skirt ?? this.skirt,
    matte: matte ?? this.matte,
    dome: dome ?? this.dome,
    printed: printed ?? this.printed,
  );

  /// The shape between [a] and [b] at [t]. [matte] and [printed] change half way.
  static StudioKeyForm lerp(StudioKeyForm a, StudioKeyForm b, double t) {
    if (identical(a, b)) return a;
    return StudioKeyForm(
      travel: lerpDouble(a.travel, b.travel, t)!,
      height: lerpDouble(a.height, b.height, t)!,
      sheen: lerpDouble(a.sheen, b.sheen, t)!,
      skirt: lerpDouble(a.skirt, b.skirt, t)!,
      matte: t < 0.5 ? a.matte : b.matte,
      dome: lerpDouble(a.dome, b.dome, t)!,
      printed: t < 0.5 ? a.printed : b.printed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioKeyForm &&
      other.travel == travel &&
      other.height == height &&
      other.sheen == sheen &&
      other.skirt == skirt &&
      other.matte == matte &&
      other.dome == dome &&
      other.printed == printed;

  @override
  int get hashCode =>
      Object.hash(travel, height, sheen, skirt, matte, dome, printed);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('travel', travel, defaultValue: 1))
      ..add(DoubleProperty('height', height, defaultValue: 1))
      ..add(DoubleProperty('sheen', sheen, defaultValue: 1))
      ..add(DoubleProperty('skirt', skirt, defaultValue: 0))
      ..add(FlagProperty('matte', value: matte, ifTrue: 'matte'))
      ..add(DoubleProperty('dome', dome, defaultValue: 0))
      ..add(FlagProperty('printed', value: printed, ifTrue: 'printed'));
  }
}

/// How the labels on buttons and panels look.
enum StudioLegendPrint {
  /// Printed on the surface. The default.
  printed,

  /// Engraved, with a light lower edge and a shadow at the top.
  engraved,

  /// Lit from behind, so that light text glows in its own colour. Dark text on a light button looks printed.
  backlit;

  /// The shadows for text in [color] on [colors]; null for [printed].
  List<Shadow>? shadows(StudioColors colors, Color color) => switch (this) {
    printed => null,
    engraved => [
      Shadow(
        color: colors.edgeLight.withValues(alpha: colors.edgeLight.a * 0.9),
        offset: const Offset(0, 1),
      ),
      Shadow(
        color: colors.shadow.withValues(alpha: 0.35),
        offset: const Offset(0, -0.5),
      ),
    ],
    backlit when color.computeLuminance() < 0.25 => null,
    backlit => [
      Shadow(color: color.withValues(alpha: 0.6), blurRadius: 6),
      Shadow(color: color.withValues(alpha: 0.35), blurRadius: 1.5),
    ],
  };
}

/// The shape of an indicator light.
enum StudioLampShape {
  /// Round. The default.
  round,

  /// Square.
  square,

  /// A bar, as wide as the others and less than half as high.
  bar,

  /// A ring round a dark centre.
  ring,
}

/// An indicator light: its shape, its lens and its glow.
///
/// ```dart
/// StudioLampForm.jewel.copyWith(glow: 1.5)
/// ```
@immutable
class StudioLampForm with Diagnosticable {
  /// A light of your own.
  const StudioLampForm({
    this.shape = StudioLampShape.round,
    this.faceted = false,
    this.glow = 1,
  });

  /// A round light, the default.
  static const round = StudioLampForm();

  /// A square light.
  static const square = StudioLampForm(shape: StudioLampShape.square);

  /// A light as a bar.
  static const bar = StudioLampForm(shape: StudioLampShape.bar);

  /// A light as a ring.
  static const ring = StudioLampForm(shape: StudioLampShape.ring);

  /// A light with a cut lens, as on old amplifiers.
  static const jewel = StudioLampForm(faceted: true, glow: 1.4);

  /// The shape.
  final StudioLampShape shape;

  /// Whether it has a cut lens.
  final bool faceted;

  /// How strong it glows: 1 is the default, 0 is none.
  final double glow;

  /// A copy with the given values replaced.
  StudioLampForm copyWith({
    StudioLampShape? shape,
    bool? faceted,
    double? glow,
  }) => StudioLampForm(
    shape: shape ?? this.shape,
    faceted: faceted ?? this.faceted,
    glow: glow ?? this.glow,
  );

  /// The light between [a] and [b] at [t]. The shape and the lens change half way.
  static StudioLampForm lerp(StudioLampForm a, StudioLampForm b, double t) {
    if (identical(a, b)) return a;
    return StudioLampForm(
      shape: t < 0.5 ? a.shape : b.shape,
      faceted: t < 0.5 ? a.faceted : b.faceted,
      glow: lerpDouble(a.glow, b.glow, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is StudioLampForm &&
      other.shape == shape &&
      other.faceted == faceted &&
      other.glow == glow;

  @override
  int get hashCode => Object.hash(shape, faceted, glow);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<StudioLampShape>('shape', shape))
      ..add(FlagProperty('faceted', value: faceted, ifTrue: 'jewel'))
      ..add(DoubleProperty('glow', glow, defaultValue: 1));
  }
}
