import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'parts/face.dart';
import 'theme.dart';

/// What a surface is made of. All but [paint] are glass: they blur the page
/// behind them and lay a tint over it, strong enough for the text to stay easy
/// to read.
enum FrostedMaterial {
  /// No glass: only the surface's own colours, as for a button or a toast.
  paint,

  /// The thinnest glass, for a card directly on the page.
  sheer,

  /// The usual glass, for a group of rows, a secondary button or a chip.
  pane,

  /// Glass that is a little darker than what is round it, for a text field.
  well,

  /// Thick glass, for what is over a page: a sheet, a dialog, a menu or a
  /// popover. The page behind it is darker and blurred
  /// ([FrostedMaterials.scrim], [FrostedMaterials.soften]).
  slab,

  /// Glass for the bars under which the content scrolls: the top bar, the bar
  /// at the bottom, the sidebar and a fixed header.
  bar;

  /// Whether it is glass: all but [paint].
  bool get isGlass => this != paint;
}

/// The blur and the colour matrix for a surface that draws the
/// [FrostedMaterialRecipe.floor] itself. The colours are the same as with
/// [FrostedMaterialRecipe.clearedFilter], but where nothing is behind the
/// glass, nothing is drawn.
(double, List<double>) frostedPaneBlur(
  FrostedMaterialRecipe glass,
  double level, {
  double presence = 1,
}) {
  final left = 1 - glass.floor * presence.clamp(0.0, 1.0);
  return glass._blurAt(level, presence, of: left > 0 ? left : 1);
}

/// How one kind of glass is drawn: the page behind it with [blur] and
/// [saturation], between [floor] and [ceiling] in brightness, then the [tint],
/// the [rim], the [sheen] and the [shadows].
///
/// With [FrostedThemeData.opaqueMaterials] it is only [opaque].
@immutable
class FrostedMaterialRecipe {
  /// A kind of glass from its values.
  const FrostedMaterialRecipe({
    required this.blur,
    required this.saturation,
    required this.tint,
    required this.raised,
    required this.rim,
    required this.sheen,
    required this.opaque,
    this.floor = 0,
    this.ceiling = 1,
    this.shade,
    this.shadows = const <BoxShadow>[],
  });

  /// The strength of the blur, as the `sigma` of [ui.ImageFilter.blur].
  final double blur;

  /// How strong the colours behind the glass are; 1 keeps them.
  final double saturation;

  /// How bright black looks behind the glass, from 0 to 1. Light glass has
  /// more, so that dark text stays easy to read.
  final double floor;

  /// How bright white looks behind the glass, from 0 to 1. Dark glass has less,
  /// so that light text stays easy to read.
  final double ceiling;

  /// The colour over the blurred page, thin enough for the page to show
  /// through.
  final Color tint;

  /// The colour for this glass on another glass. It is then not blurred again.
  final Color raised;

  /// The light line inside its edge, 1 wide.
  final Color rim;

  /// The light at the top.
  final Color sheen;

  /// The shade at the top of a text field; null for none.
  final Color? shade;

  /// The shadows, with the first one on top.
  final List<BoxShadow> shadows;

  /// The colour instead of the glass when all glass is opaque.
  final Color opaque;

  /// The filter for the page behind the glass: a blur, and then a colour matrix
  /// for its saturation and its brightness.
  ///
  /// [floor] isn't in it, because a matrix that adds something would also draw
  /// where nothing is behind the glass. It is drawn after it with
  /// [BlendMode.plus].
  ui.ImageFilter get filter => ui.ImageFilter.compose(
    outer: ui.ColorFilter.matrix(_matrix),
    inner: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
  );

  /// The [filter] with less blur, for a surface that becomes clear: at a
  /// [level] of 1 it has 30% of its blur, and the same colours.
  ///
  /// [presence] is how much of the glass has appeared, from 0 to 1: while a
  /// panel opens, the blur and the colours grow to their full strength.
  ui.ImageFilter clearedFilter(double level, {double presence = 1}) =>
      level <= 0 && presence >= 1 ? filter : _filterAt(level, presence);

  // [clearedFilter], its colours as a share of [of].
  ui.ImageFilter _filterAt(double level, double presence, {double of = 1}) {
    final (sigma, matrix) = _blurAt(level, presence, of: of);
    return ui.ImageFilter.compose(
      outer: ui.ColorFilter.matrix(matrix),
      inner: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
    );
  }

  (double, List<double>) _blurAt(
    double level,
    double presence, {
    double of = 1,
  }) {
    final formed = presence.clamp(0.0, 1.0);
    final sigma = blur * (1 - .7 * level.clamp(0.0, 1.0)) * formed;
    final matrix = _matrix;
    for (var i = 0; i < 15; i++) {
      final identity = i % 6 == 0 ? 1.0 : 0.0;
      matrix[i] = (identity + (matrix[i] - identity) * formed) / of;
    }
    return (sigma, matrix);
  }

  // The luma weights CSS's saturate() keeps.
  static const List<double> _luma = [0.213, 0.715, 0.072];

  // Lightness scales by the span; colour (each channel's distance from the
  // grey of its lightness) by [_colour].
  List<double> get _matrix {
    final m = frostedSaturate(saturation);
    final light = ceiling - floor;
    final colour = _colour;
    for (var row = 0; row < 3; row++) {
      for (var col = 0; col < 3; col++) {
        final i = row * 5 + col;
        m[i] = colour * m[i] + (light - colour) * _luma[col];
      }
    }
    return m;
  }

  // How much of a hue's colour comes through: all of it on light glass (its
  // floor lifts it clear of dark words), and on dark glass half the way
  // from the lightness it keeps to all of it, so a saturated red or magenta
  // dims too under light words.
  double get _colour => ceiling >= 1 ? 1 : (1 + ceiling) / 2;

  /// The colour that text on this glass is seen on when [behind] is behind it.
  Color backgroundOver(Color behind) {
    final m = _matrix;
    double seen(int row) {
      final c =
          m[row * 5] * behind.r +
          m[row * 5 + 1] * behind.g +
          m[row * 5 + 2] * behind.b;
      return (c.clamp(0.0, 1.0) + floor).clamp(0.0, 1.0);
    }

    return Color.alphaBlend(
      tint,
      Color.from(alpha: 1, red: seen(0), green: seen(1), blue: seen(2)),
    );
  }

  /// A copy with the given values.
  FrostedMaterialRecipe copyWith({
    double? blur,
    double? saturation,
    Color? tint,
    Color? raised,
    Color? rim,
    Color? sheen,
    Color? opaque,
    double? floor,
    double? ceiling,
    Color? shade,
    List<BoxShadow>? shadows,
  }) => FrostedMaterialRecipe(
    blur: blur ?? this.blur,
    saturation: saturation ?? this.saturation,
    tint: tint ?? this.tint,
    raised: raised ?? this.raised,
    rim: rim ?? this.rim,
    sheen: sheen ?? this.sheen,
    opaque: opaque ?? this.opaque,
    floor: floor ?? this.floor,
    ceiling: ceiling ?? this.ceiling,
    shade: shade ?? this.shade,
    shadows: shadows ?? this.shadows,
  );

  /// Between [a] and [b].
  static FrostedMaterialRecipe lerp(
    FrostedMaterialRecipe a,
    FrostedMaterialRecipe b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedMaterialRecipe(
      blur: ui.lerpDouble(a.blur, b.blur, t)!,
      saturation: ui.lerpDouble(a.saturation, b.saturation, t)!,
      tint: Color.lerp(a.tint, b.tint, t)!,
      raised: Color.lerp(a.raised, b.raised, t)!,
      rim: Color.lerp(a.rim, b.rim, t)!,
      sheen: Color.lerp(a.sheen, b.sheen, t)!,
      opaque: Color.lerp(a.opaque, b.opaque, t)!,
      floor: ui.lerpDouble(a.floor, b.floor, t)!,
      ceiling: ui.lerpDouble(a.ceiling, b.ceiling, t)!,
      shade: Color.lerp(a.shade, b.shade, t),
      shadows: BoxShadow.lerpList(a.shadows, b.shadows, t) ?? const [],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FrostedMaterialRecipe &&
      other.blur == blur &&
      other.saturation == saturation &&
      other.floor == floor &&
      other.ceiling == ceiling &&
      other.tint == tint &&
      other.raised == raised &&
      other.rim == rim &&
      other.sheen == sheen &&
      other.shade == shade &&
      other.opaque == opaque &&
      _sameShadows(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(
    blur,
    saturation,
    floor,
    ceiling,
    tint,
    raised,
    rim,
    sheen,
    shade,
    opaque,
    Object.hashAll(shadows),
  );

  static bool _sameShadows(List<BoxShadow> a, List<BoxShadow> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// The glass of a theme: a [FrostedMaterialRecipe] for each [FrostedMaterial],
/// and what happens to the page behind a sheet or a dialog.
@immutable
class FrostedMaterials {
  /// Glass from its kinds.
  const FrostedMaterials({
    required this.sheer,
    required this.pane,
    required this.well,
    required this.slab,
    required this.bar,
    required this.scrim,
    required this.soften,
  });

  /// For a card directly on the page.
  final FrostedMaterialRecipe sheer;

  /// For a group of rows or a secondary button.
  final FrostedMaterialRecipe pane;

  /// For a text field.
  final FrostedMaterialRecipe well;

  /// For what is over a page: sheets, dialogs and menus.
  final FrostedMaterialRecipe slab;

  /// For the bars.
  final FrostedMaterialRecipe bar;

  /// The colour over the page behind a sheet or a dialog.
  final Color scrim;

  /// The strength of the blur of the page behind a sheet or a dialog.
  final double soften;

  /// A copy with the given values.
  FrostedMaterials copyWith({
    FrostedMaterialRecipe? sheer,
    FrostedMaterialRecipe? pane,
    FrostedMaterialRecipe? well,
    FrostedMaterialRecipe? slab,
    FrostedMaterialRecipe? bar,
    Color? scrim,
    double? soften,
  }) => FrostedMaterials(
    sheer: sheer ?? this.sheer,
    pane: pane ?? this.pane,
    well: well ?? this.well,
    slab: slab ?? this.slab,
    bar: bar ?? this.bar,
    scrim: scrim ?? this.scrim,
    soften: soften ?? this.soften,
  );

  /// A copy with a [change] to every kind, as in `materials.map((r) =>
  /// r.copyWith(blur: r.blur * 2))`.
  FrostedMaterials map(
    FrostedMaterialRecipe Function(FrostedMaterialRecipe recipe) change,
  ) => copyWith(
    sheer: change(sheer),
    pane: change(pane),
    well: change(well),
    slab: change(slab),
    bar: change(bar),
  );

  /// Between [a] and [b].
  static FrostedMaterials lerp(
    FrostedMaterials a,
    FrostedMaterials b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    return FrostedMaterials(
      sheer: FrostedMaterialRecipe.lerp(a.sheer, b.sheer, t),
      pane: FrostedMaterialRecipe.lerp(a.pane, b.pane, t),
      well: FrostedMaterialRecipe.lerp(a.well, b.well, t),
      slab: FrostedMaterialRecipe.lerp(a.slab, b.slab, t),
      bar: FrostedMaterialRecipe.lerp(a.bar, b.bar, t),
      scrim: Color.lerp(a.scrim, b.scrim, t)!,
      soften: ui.lerpDouble(a.soften, b.soften, t)!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FrostedMaterials &&
      other.sheer == sheer &&
      other.pane == pane &&
      other.well == well &&
      other.slab == slab &&
      other.bar == bar &&
      other.scrim == scrim &&
      other.soften == soften;

  @override
  int get hashCode => Object.hash(sheer, pane, well, slab, bar, scrim, soften);

  /// The recipe for a [material]; null for [FrostedMaterial.paint].
  FrostedMaterialRecipe? of(FrostedMaterial material) => switch (material) {
    FrostedMaterial.paint => null,
    FrostedMaterial.sheer => sheer,
    FrostedMaterial.pane => pane,
    FrostedMaterial.well => well,
    FrostedMaterial.slab => slab,
    FrostedMaterial.bar => bar,
  };

  /// Every colour that text on glass can be seen on: each kind of glass over
  /// black, white and the strongest colours, also on another glass and when it
  /// is opaque.
  List<Color> grounds() => [
    for (final glass in [sheer, pane, well, slab, bar]) ...[
      for (final behind in _behind) ...[
        glass.backgroundOver(behind),
        Color.alphaBlend(glass.raised, glass.backgroundOver(behind)),
      ],
      glass.opaque,
    ],
  ];

  /// The glass for the colours of a [theme]. Each kind has a tint in the
  /// theme's glass colour, and its own limits for the brightness of what is
  /// behind it.
  static FrostedMaterials derive(FrostedThemeData theme) =>
      _derived[theme] ??= _derive(
        dark: theme.isDark,
        background: theme.colorScheme.background,
        textPrimary: theme.colorScheme.textPrimary,
        textSecondary: theme.colorScheme.textSecondary,
        textTertiary: theme.colorScheme.textTertiary,
        glassFill: theme.glass.fill,
      );

  static final Expando<FrostedMaterials> _derived = Expando<FrostedMaterials>(
    'frosted materials',
  );

  /// What a page can have behind the glass: black, white and the strongest
  /// colours.
  static const List<Color> _behind = [
    Color(0xFF000000),
    Color(0xFFFFFFFF),
    Color(0xFFFF0000),
    Color(0xFF00FF00),
    Color(0xFF0000FF),
    Color(0xFFFFFF00),
    Color(0xFFFF00FF),
    Color(0xFF00FFFF),
  ];

  static FrostedMaterials _derive({
    required bool dark,
    required Color background,
    required Color textPrimary,
    required Color textSecondary,
    required Color textTertiary,
    required Color glassFill,
  }) {
    final tintColour = glassFill.withValues(alpha: 1);
    final wellColour = dark
        ? Color.lerp(tintColour, const Color(0xFF000000), .35)!
        : Color.lerp(tintColour, background, .55)!;
    const white = Color(0xFFFFFFFF);
    const black = Color(0xFF000000);
    final ink = textPrimary;
    final rim = dark
        ? white.withValues(alpha: .10)
        : ink.withValues(alpha: .07);
    final sheen = dark
        ? white.withValues(alpha: .16)
        : white.withValues(alpha: .95);
    final shadowInk = dark ? black : ink;
    BoxShadow drop(double y, double blur, double alpha) => BoxShadow(
      color: shadowInk.withValues(alpha: alpha),
      offset: Offset(0, y),
      blurRadius: blur,
    );

    // One glass: its look, and the range what is behind it is drawn into:
    // light glass lifts black to its [floor], dark glass lowers white to its
    // [ceiling]. Colour still comes through; the shape of a dark or a bright
    // thing behind does not.
    FrostedMaterialRecipe glass({
      required double blur,
      required double saturation,
      required Color tint,
      required Color raised,
      required double floor,
      required double ceiling,
      Color? rimColour,
      Color? sheenColour,
      Color? shade,
      List<BoxShadow> shadows = const <BoxShadow>[],
    }) {
      FrostedMaterialRecipe at(Color opaque) => FrostedMaterialRecipe(
        blur: blur,
        saturation: saturation,
        floor: dark ? 0 : floor,
        ceiling: dark ? ceiling : 1,
        tint: tint,
        raised: raised,
        rim: rimColour ?? rim,
        sheen: sheenColour ?? sheen,
        shade: shade,
        shadows: shadows,
        opaque: opaque,
      );
      return at(at(black).backgroundOver(background));
    }

    Color tint(Color c, double a) => c.withValues(alpha: a);
    return FrostedMaterials(
      sheer: glass(
        blur: 18,
        floor: 0.6172429919242859,
        ceiling: 0.09831732511520386,
        saturation: dark ? 1.5 : 1.8,
        tint: tint(tintColour, dark ? .34 : .28),
        raised: dark
            ? white.withValues(alpha: .06)
            : white.withValues(alpha: .55),
        shadows: [drop(1, 2, dark ? .30 : .04), drop(8, 24, dark ? .30 : .06)],
      ),
      pane: glass(
        blur: 22,
        floor: 0.5693983435630798,
        ceiling: 0.09935194253921509,
        saturation: dark ? 1.5 : 1.8,
        tint: tint(tintColour, dark ? .40 : .36),
        raised: dark
            ? white.withValues(alpha: .08)
            : white.withValues(alpha: .7),
        shadows: [drop(1, 2, dark ? .28 : .05)],
      ),
      well: glass(
        blur: 10,
        floor: 0.6358489990234375,
        ceiling: 0.3973199129104614,
        saturation: dark ? 1.3 : 1.4,
        tint: tint(wellColour, dark ? .46 : .34),
        raised: dark
            ? black.withValues(alpha: .22)
            : ink.withValues(alpha: .04),
        // In light mode a well's rim is the lit hairline, a field's: glass has
        // no dark edge.
        rimColour: dark
            ? white.withValues(alpha: .08)
            : white.withValues(alpha: .85),
        sheenColour: dark
            ? white.withValues(alpha: .04)
            : white.withValues(alpha: .0),
        shade: dark ? black.withValues(alpha: .35) : ink.withValues(alpha: .07),
      ),
      // The thickest glass, what floats over the page: a dark or a bright
      // control below moves a row's ground by a few percent at most
      // (glass_test.dart), while the colour behind still glows through.
      slab: glass(
        blur: 40,
        floor: 0.78,
        ceiling: 0.22,
        saturation: dark ? 1.4 : 1.7,
        tint: tint(tintColour, dark ? .62 : .6),
        raised: dark
            ? white.withValues(alpha: .07)
            : white.withValues(alpha: .65),
        rimColour: dark
            ? white.withValues(alpha: .14)
            : ink.withValues(alpha: .08),
        shadows: [drop(2, 6, dark ? .35 : .06), drop(24, 64, dark ? .50 : .16)],
      ),
      bar: glass(
        blur: 26,
        floor: 0.5078838467597961,
        ceiling: 0.1682637333869934,
        saturation: dark ? 1.5 : 1.8,
        tint: tint(tintColour, dark ? .48 : .44),
        raised: dark
            ? white.withValues(alpha: .08)
            : white.withValues(alpha: .7),
      ),
      scrim: dark
          ? black.withValues(alpha: .42)
          : textPrimary.withValues(alpha: .18),
      soften: 6,
    );
  }
}

/// The same as [FrostedMaterials.derive], from single colours instead of a
/// theme. For the theme itself.
FrostedMaterials frostedMaterialsOf({
  required bool dark,
  required Color background,
  required Color textPrimary,
  required Color textSecondary,
  required Color textTertiary,
  required Color glassFill,
}) => FrostedMaterials._derive(
  dark: dark,
  background: background,
  textPrimary: textPrimary,
  textSecondary: textSecondary,
  textTertiary: textTertiary,
  glassFill: glassFill,
);

/// What is behind every page and shows through the glass. `FrostedScaffold`
/// draws it, and it stays in place while the page scrolls. Set it with
/// [FrostedThemeData.backdrop].
@immutable
class FrostedBackdrop {
  const FrostedBackdrop._(
    this.kind, {
    this.color,
    this.image,
    this.decoration,
    this.brightness,
  });

  /// Three soft patches of the theme's colours over its background. The
  /// default.
  const FrostedBackdrop.dawn() : this._(FrostedBackdropKind.dawn);

  /// A night sky with stars, for light and dark mode: deep blue to violet, with
  /// two patches of light.
  ///
  /// Text directly on it is light in light mode too, while text on glass keeps
  /// its colour ([FrostedPageForeground]).
  const FrostedBackdrop.night() : this._(FrostedBackdropKind.night);

  /// A picture over the whole window. The text directly on it is light or dark
  /// by its [brightness], which is measured when you don't give it
  /// ([FrostedPageForeground]).
  const FrostedBackdrop.image(ImageProvider image, {Brightness? brightness})
    : this._(FrostedBackdropKind.image, image: image, brightness: brightness);

  /// One [color]; null uses the background of the theme.
  const FrostedBackdrop.plain([Color? color])
    : this._(FrostedBackdropKind.plain, color: color);

  /// Any [Decoration] over the whole window, such as a gradient. The text
  /// directly on it is light or dark by its [brightness], which is measured
  /// when you don't give it ([FrostedPageForeground]).
  ///
  /// ```dart
  /// FrostedBackdrop.decoration(BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF8EC5FC), Color(0xFFE0C3FC)])))
  /// ```
  const FrostedBackdrop.decoration(
    Decoration decoration, {
    Brightness? brightness,
  }) : this._(
         FrostedBackdropKind.decoration,
         decoration: decoration,
         brightness: brightness,
       );

  /// The kind of backdrop.
  final FrostedBackdropKind kind;

  /// The colour of a plain one.
  final Color? color;

  /// The picture.
  final ImageProvider? image;

  /// The decoration.
  final Decoration? decoration;

  /// Whether a picture or a decoration is light or dark where text is directly
  /// on it; null measures it. The other kinds don't need it.
  final Brightness? brightness;

  /// Whether it is the night sky, on which light glass looks like a bright
  /// panel.
  bool get isDark => kind == FrostedBackdropKind.night;

  @override
  bool operator ==(Object other) =>
      other is FrostedBackdrop &&
      other.kind == kind &&
      other.color == color &&
      other.image == image &&
      other.decoration == decoration &&
      other.brightness == brightness;

  @override
  int get hashCode => Object.hash(kind, color, image, decoration, brightness);

  @override
  String toString() => 'FrostedBackdrop.${kind.name}';
}

/// The kinds of [FrostedBackdrop].
enum FrostedBackdropKind {
  /// Three soft patches of the theme's colours over its background.
  dawn,

  /// A night sky with stars, for light and dark mode.
  night,

  /// A picture.
  image,

  /// One colour.
  plain,

  /// A decoration.
  decoration,
}

/// How strong all glass is, from [ultraThin], through which the page is almost
/// clear, to [ultraThick], which is like milk glass. It changes the blur and
/// the tint together.
///
/// [FrostedThemeData.materials] of your own are drawn as you give them.
///
/// ```dart
/// FrostedThemeData.opal().copyWith(thickness: FrostedGlassThickness.thick)
/// ```
enum FrostedGlassThickness {
  /// Half the blur, and 55% of the tint.
  ultraThin(blur: .5, tint: .55),

  /// 75% of the blur, and 80% of the tint.
  thin(blur: .75, tint: .8),

  /// The default.
  regular(blur: 1, tint: 1),

  /// 35% more blur, and 25% more tint.
  thick(blur: 1.35, tint: 1.25),

  /// 70% more blur, and 50% more tint.
  ultraThick(blur: 1.7, tint: 1.5);

  const FrostedGlassThickness({required this.blur, required this.tint});

  /// The factor for the blur.
  final double blur;

  /// The factor for the opacity of the tint, which is 1 at most.
  final double tint;

  /// These [materials] with the blur and the tint of this thickness.
  FrostedMaterials apply(FrostedMaterials materials) => this == regular
      ? materials
      : materials.map(
          (r) => r.copyWith(
            blur: r.blur * blur,
            tint: r.tint.withValues(alpha: math.min(1, r.tint.a * tint)),
          ),
        );
}

/// The grain on all glass, as on frosted glass. [amount] is how strong it is,
/// and [scale] how coarse.
///
/// ```dart
/// FrostedThemeData.opal().copyWith(grain: FrostedGrain.fine)
/// ```
@immutable
class FrostedGrain with Diagnosticable {
  /// A grain with this [amount] and [scale].
  const FrostedGrain({this.amount = 0, this.scale = 1});

  /// No grain. The default.
  static const FrostedGrain none = FrostedGrain();

  /// A fine grain.
  static const FrostedGrain fine = FrostedGrain(amount: .06);

  /// A coarse grain, as on sandblasted glass.
  static const FrostedGrain coarse = FrostedGrain(amount: .09, scale: 2.5);

  /// How strong it is, from 0 to 1.
  final double amount;

  /// The size of a grain, in pixels.
  final double scale;

  /// Whether there is no grain.
  bool get isNone => amount <= 0;

  /// A copy with the given values.
  FrostedGrain copyWith({double? amount, double? scale}) =>
      FrostedGrain(amount: amount ?? this.amount, scale: scale ?? this.scale);

  /// Between [a] and [b].
  static FrostedGrain lerp(FrostedGrain a, FrostedGrain b, double t) =>
      identical(a, b)
      ? a
      : FrostedGrain(
          amount: ui.lerpDouble(a.amount, b.amount, t)!,
          scale: ui.lerpDouble(a.scale, b.scale, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is FrostedGrain && other.amount == amount && other.scale == scale;

  @override
  int get hashCode => Object.hash(amount, scale);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('amount', amount))
      ..add(DoubleProperty('scale', scale));
  }
}

/// The light line round all glass, and the light on its side. [angle] is the
/// direction from which the light comes.
///
/// A field, a checkbox, a radio button and a switch keep their line at a low
/// [strength], because an empty one couldn't be seen without it.
///
/// ```dart
/// FrostedThemeData.opal().copyWith(rim: const FrostedRim(strength: 1.6))
/// ```
@immutable
class FrostedRim with Diagnosticable {
  /// A line with this [width] and [strength], with light from [angle].
  const FrostedRim({this.width = 1, this.strength = 1, this.angle = 0});

  /// The default: 1 wide, with light from above.
  static const FrostedRim look = FrostedRim();

  /// No line and no light.
  static const FrostedRim none = FrostedRim(strength: 0);

  /// How wide the line and the light are.
  final double width;

  /// How bright they are; 1 is the default, and 0 is none.
  final double strength;

  /// The direction from which the light comes, in degrees clockwise from the
  /// top.
  final double angle;

  /// This [color] at the [strength] of the line.
  Color lit(Color color) => strength == 1
      ? color
      : color.withValues(alpha: math.min(1, color.a * strength));

  /// A copy with the given values.
  FrostedRim copyWith({double? width, double? strength, double? angle}) =>
      FrostedRim(
        width: width ?? this.width,
        strength: strength ?? this.strength,
        angle: angle ?? this.angle,
      );

  /// Between [a] and [b].
  static FrostedRim lerp(FrostedRim a, FrostedRim b, double t) =>
      identical(a, b)
      ? a
      : FrostedRim(
          width: ui.lerpDouble(a.width, b.width, t)!,
          strength: ui.lerpDouble(a.strength, b.strength, t)!,
          angle: ui.lerpDouble(a.angle, b.angle, t)!,
        );

  @override
  bool operator ==(Object other) =>
      other is FrostedRim &&
      other.width == width &&
      other.strength == strength &&
      other.angle == angle;

  @override
  int get hashCode => Object.hash(width, strength, angle);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('width', width))
      ..add(DoubleProperty('strength', strength))
      ..add(DoubleProperty('angle', angle));
  }
}
