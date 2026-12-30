import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'style.dart';
import 'theme.dart';

Color _shift(
  Color c, {
  double light = 0,
  double saturation = 0,
  double hue = 0,
}) {
  final h = HSLColor.fromColor(c);
  return h
      .withLightness((h.lightness + light).clamp(0.0, 1.0))
      .withSaturation((h.saturation + saturation).clamp(0.0, 1.0))
      .withHue((h.hue + hue) % 360)
      .toColor();
}

/// The contrast between [a] and [b], from 1 to 21.
double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

/// The colours of one kind of surface: the surface itself ([face]), lighter and
/// darker ones for its edges, its outline, and the text on it ([onFace]).
///
/// ```dart
/// final berry = PixelRamp.shaded(const Color(0xFFC8287A), onFace: const Color(0xFFFFFFFF));
/// ```
///
/// {@category Colour}
@immutable
class PixelRamp with Diagnosticable {
  /// Colours with every value given.
  const PixelRamp({
    required this.light,
    required this.face,
    required this.shade,
    required this.band,
    required this.edge,
    required this.onFace,
  });

  /// Colours made from [face].
  ///
  /// [spread] makes the steps between them larger or smaller. When [edge] is
  /// null, the outline is a dark shade of [face].
  factory PixelRamp.shaded(
    Color face, {
    required Color onFace,
    Color? edge,
    double spread = 1,
  }) {
    final hue = HSLColor.fromColor(face).hue;
    double toward(double target, double most) {
      final d = ((target - hue + 540) % 360) - 180;
      return d.sign * (d.abs() < most ? d.abs() : most);
    }

    return PixelRamp(
      light: _shift(
        face,
        light: 0.16 * spread,
        saturation: -0.02,
        hue: toward(60, 10),
      ),
      face: face,
      shade: _shift(
        face,
        light: -0.09 * spread,
        saturation: 0.04,
        hue: toward(240, 8),
      ),
      band: _shift(
        face,
        light: -0.22 * spread,
        saturation: 0.02,
        hue: toward(240, 16),
      ),
      edge: edge ?? _shift(face, light: -0.42, hue: toward(240, 22)),
      onFace: onFace,
    );
  }

  /// The light edges at the top and the start.
  final Color light;

  /// The surface.
  final Color face;

  /// The dark edges at the bottom and the end, and the surface when pressed.
  final Color shade;

  /// The front of a raised button, below its surface.
  final Color band;

  /// The outline.
  final Color edge;

  /// The text and icons on the surface.
  final Color onFace;

  /// A copy with the given colours replaced.
  PixelRamp copyWith({
    Color? light,
    Color? face,
    Color? shade,
    Color? band,
    Color? edge,
    Color? onFace,
  }) => PixelRamp(
    light: light ?? this.light,
    face: face ?? this.face,
    shade: shade ?? this.shade,
    band: band ?? this.band,
    edge: edge ?? this.edge,
    onFace: onFace ?? this.onFace,
  );

  /// [a] up to the middle, then [b]; the colours are never mixed.
  static PixelRamp lerp(PixelRamp a, PixelRamp b, double t) => t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelRamp &&
      other.light == light &&
      other.face == face &&
      other.shade == shade &&
      other.band == band &&
      other.edge == edge &&
      other.onFace == onFace;

  @override
  int get hashCode => Object.hash(light, face, shade, band, edge, onFace);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('light', light))
      ..add(ColorProperty('face', face))
      ..add(ColorProperty('shade', shade))
      ..add(ColorProperty('band', band))
      ..add(ColorProperty('edge', edge))
      ..add(ColorProperty('onFace', onFace));
  }
}

/// Pixel's colours by role: the page, the text, the outlines, and a [PixelRamp]
/// for each kind of surface.
///
/// Make some from a few colours of your own with [PixelColors.from].
///
/// ```dart
/// final colors = PixelColors.from(brightness: Brightness.light, fill: const Color(0xFF2F8F4E));
/// ```
///
/// {@category Colour}
@immutable
class PixelColors with Diagnosticable {
  /// Colours with every value given.
  const PixelColors({
    required this.brightness,
    required this.background,
    required this.text,
    required this.textMuted,
    required this.textFaint,
    required this.edge,
    required this.shadow,
    required this.focus,
    required this.selection,
    required this.surface,
    required this.well,
    required this.key,
    required this.fill,
    required this.danger,
    required this.success,
    required this.warning,
    required this.info,
  });

  /// Light mode: a cream page with dark purple text, and blue as the main
  /// colour.
  factory PixelColors.light() => PixelColors.from(
    brightness: Brightness.light,
    background: const Color(0xFFEFE6CF),
    surface: const Color(0xFFFBF6E8),
    edge: const Color(0xFF33265A),
    text: const Color(0xFF251A3E),
    textMuted: const Color(0xFF66597F),
    fill: const Color(0xFF4660E6),
    onFill: const Color(0xFFFFFFFF),
    focus: const Color(0xFFE8452C),
  );

  /// Dark mode: a dark blue page with light text, and gold as the main colour.
  factory PixelColors.dark() => PixelColors.from(
    brightness: Brightness.dark,
    background: const Color(0xFF0E1030),
    surface: const Color(0xFF262F78),
    edge: const Color(0xFFDFE4FF),
    text: const Color(0xFFEEF0FF),
    textMuted: const Color(0xFFB4B8E2),
    fill: const Color(0xFFFFCC3D),
    onFill: const Color(0xFF2A1405),
    focus: const Color(0xFFFFE066),
  );

  /// The old name of [PixelColors.light].
  @Deprecated(
    'Use PixelColors.light. This was deprecated after pixel_art_ui 5.2.1.',
  )
  factory PixelColors.day() = PixelColors.light;

  /// The old name of [PixelColors.dark].
  @Deprecated(
    'Use PixelColors.dark. This was deprecated after pixel_art_ui 5.2.1.',
  )
  factory PixelColors.night() = PixelColors.dark;

  /// Colours for [brightness] from a few of your own.
  ///
  /// [fill] is the main colour. The others can be left out: they are then
  /// Pixel's own, or made from those you give.
  factory PixelColors.from({
    required Brightness brightness,
    required Color fill,
    Color? onFill,
    Color? background,
    Color? surface,
    Color? edge,
    Color? text,
    Color? textMuted,
    Color? focus,
    Color? danger,
    Color? success,
    Color? warning,
    Color? info,
  }) {
    final night = brightness == Brightness.dark;
    final ground =
        background ??
        (night ? const Color(0xFF0E1030) : const Color(0xFFEFE6CF));
    final face =
        surface ?? (night ? const Color(0xFF262F78) : const Color(0xFFFBF6E8));
    final ink =
        edge ?? (night ? const Color(0xFFDFE4FF) : const Color(0xFF33265A));
    final words =
        text ?? (night ? const Color(0xFFEEF0FF) : const Color(0xFF251A3E));
    final muted = textMuted ?? Color.lerp(words, ground, night ? 0.35 : 0.42)!;
    final deep = night ? const Color(0xFF06071A) : ink;
    final onStatus = night ? const Color(0xFF0A0A14) : const Color(0xFFFFFFFF);
    // A status the app colours itself takes Pixel's words while they read on
    // it, else the palette's own ink or ground, whichever reads better.
    Color readOn(Color face, Color usual) => _contrast(usual, face) >= 4.5
        ? usual
        : _contrast(words, face) >= _contrast(ground, face)
        ? words
        : ground;
    PixelRamp status(Color c) =>
        PixelRamp.shaded(c, onFace: readOn(c, onStatus), edge: deep);
    final wellFace = night
        ? _shift(face, light: -0.07)
        : _shift(face, light: 0.03);
    final warn =
        warning ?? (night ? const Color(0xFFFF8A3D) : const Color(0xFFE59416));
    final onFillColor =
        onFill ??
        (fill.computeLuminance() > 0.4
            ? const Color(0xFF1A1206)
            : const Color(0xFFFFFFFF));
    // The fill's own tint, taken toward the ground until the words read on it.
    final tint = _shift(fill, light: night ? -0.18 : 0.28);
    var selection = ground;
    for (var step = 0; step < 10; step++) {
      final wash = Color.lerp(tint, ground, step / 10)!;
      if (_contrast(words, wash) >= 4.5) {
        selection = wash;
        break;
      }
    }
    return PixelColors(
      brightness: brightness,
      background: ground,
      text: words,
      textMuted: muted,
      textFaint: Color.lerp(muted, ground, 0.45)!,
      edge: ink,
      shadow: night
          ? const Color(0xFF03030C)
          : _shift(ground, light: -0.30, saturation: -0.1),
      focus:
          focus ?? (night ? const Color(0xFFFFE066) : const Color(0xFFE8452C)),
      selection: selection,
      surface: PixelRamp.shaded(
        face,
        onFace: words,
        edge: ink,
        spread: night ? 0.8 : 0.45,
      ),
      well: PixelRamp(
        light: _shift(wellFace, light: 0.04),
        face: wellFace,
        shade: _shift(wellFace, light: -0.04),
        band: _shift(wellFace, light: -0.10),
        edge: ink,
        onFace: words,
      ),
      key: PixelRamp.shaded(
        night
            ? _shift(face, light: 0.12, saturation: 0.05)
            : _shift(face, light: -0.06, saturation: 0.05),
        onFace: words,
        edge: ink,
        spread: 0.7,
      ),
      fill: PixelRamp.shaded(fill, onFace: onFillColor, edge: deep),
      danger: status(
        danger ?? (night ? const Color(0xFFFF7A85) : const Color(0xFFC2302C)),
      ),
      success: status(
        success ?? (night ? const Color(0xFF4CC35E) : const Color(0xFF267F3D)),
      ),
      warning: PixelRamp(
        light: _shift(warn, light: 0.14),
        face: warn,
        shade: _shift(warn, light: -0.08),
        band: _shift(warn, light: -0.2),
        edge: deep,
        onFace: readOn(warn, const Color(0xFF2A1404)),
      ),
      info: status(
        info ?? (night ? const Color(0xFF4AB0F0) : const Color(0xFF2779BC)),
      ),
    );
  }

  /// Light or dark.
  final Brightness brightness;

  /// The page background.
  final Color background;

  /// The text.
  final Color text;

  /// Secondary text, such as a caption or a hint.
  final Color textMuted;

  /// The text and the outline of something disabled.
  final Color textFaint;

  /// The outlines.
  final Color edge;

  /// Shadows, and the dots over the page behind a dialog.
  final Color shadow;

  /// The marks around what has the focus.
  final Color focus;

  /// The background of selected text, a range of dates and the chosen row of a
  /// picker. The text on it is [text].
  final Color selection;

  /// Cards, dialogs, menus and toasts.
  final PixelRamp surface;

  /// Fields, tracks and empty checkboxes.
  final PixelRamp well;

  /// Secondary buttons and icon buttons.
  final PixelRamp key;

  /// The main colour: primary buttons, checked boxes and the filled part of a
  /// slider.
  final PixelRamp fill;

  /// Errors and destructive actions.
  final PixelRamp danger;

  /// Success.
  final PixelRamp success;

  /// Warnings.
  final PixelRamp warning;

  /// Information.
  final PixelRamp info;

  /// Whether these are the colours of dark mode.
  bool get isDark => brightness == Brightness.dark;

  /// The text of an error or a destructive action, on the page or on a
  /// secondary button.
  Color get dangerText {
    if (!isDark) return danger.shade;
    // The reddest tone that reads on a key.
    for (var step = 0; step < 10; step++) {
      final tone = Color.lerp(danger.face, danger.light, step / 10)!;
      if (_contrast(tone, key.face) >= 4.5) return tone;
    }
    return danger.light;
  }

  /// The text of a link, on the page.
  Color get linkText => isDark ? fill.face : fill.shade;

  /// A copy with the given colours replaced.
  PixelColors copyWith({
    Brightness? brightness,
    Color? background,
    Color? text,
    Color? textMuted,
    Color? textFaint,
    Color? edge,
    Color? shadow,
    Color? focus,
    Color? selection,
    PixelRamp? surface,
    PixelRamp? well,
    PixelRamp? key,
    PixelRamp? fill,
    PixelRamp? danger,
    PixelRamp? success,
    PixelRamp? warning,
    PixelRamp? info,
  }) => PixelColors(
    brightness: brightness ?? this.brightness,
    background: background ?? this.background,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textFaint: textFaint ?? this.textFaint,
    edge: edge ?? this.edge,
    shadow: shadow ?? this.shadow,
    focus: focus ?? this.focus,
    selection: selection ?? this.selection,
    surface: surface ?? this.surface,
    well: well ?? this.well,
    key: key ?? this.key,
    fill: fill ?? this.fill,
    danger: danger ?? this.danger,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    info: info ?? this.info,
  );

  /// [a] up to the middle, then [b]; the colours are never mixed.
  static PixelColors lerp(PixelColors a, PixelColors b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelColors &&
      other.brightness == brightness &&
      other.background == background &&
      other.text == text &&
      other.textMuted == textMuted &&
      other.textFaint == textFaint &&
      other.edge == edge &&
      other.shadow == shadow &&
      other.focus == focus &&
      other.selection == selection &&
      other.surface == surface &&
      other.well == well &&
      other.key == key &&
      other.fill == fill &&
      other.danger == danger &&
      other.success == success &&
      other.warning == warning &&
      other.info == info;

  @override
  int get hashCode => Object.hash(
    brightness,
    background,
    text,
    textMuted,
    textFaint,
    edge,
    shadow,
    focus,
    selection,
    surface,
    well,
    key,
    fill,
    danger,
    success,
    warning,
    info,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('text', text))
      ..add(ColorProperty('edge', edge))
      ..add(ColorProperty('focus', focus))
      ..add(DiagnosticsProperty<PixelRamp>('fill', fill));
  }
}

/// How much decoration Pixel shows, in three steps.
///
/// Each is a [PixelRelief]. To set its values one by one, give your own to
/// [PixelThemeData.relief].
///
/// {@category Theme}
enum PixelEffects implements PixelRelief {
  /// Raised buttons with light and dark edges, and cards with light and a
  /// shadow.
  full,

  /// Raised buttons with light and dark edges, and flat cards.
  quiet,

  /// Flat surfaces with an outline.
  plain;

  @override
  int get band => this == plain ? 0 : 2;

  @override
  bool get bevels => this != plain;

  @override
  bool get light => this == full;

  @override
  int get drop => this == full ? 2 : 0;

  @override
  PixelStyle asStyle() => _reliefStyle(this);
}

/// How far Pixel's components stand out.
///
/// Give it to the theme for the whole app, or to the style of one component:
///
/// ```dart
/// PixelThemeData(relief: const PixelRelief(band: 3, light: false))
///
/// PixelCard(style: const PixelRelief(drop: 0).asStyle(), child: note)
/// ```
///
/// {@category Theme}
@immutable
abstract interface class PixelRelief {
  /// A relief with these values; those you leave out are as in
  /// [PixelEffects.full].
  const factory PixelRelief({int band, bool bevels, bool light, int drop}) =
      _PixelRelief;

  /// The height of a button in art pixels; 0 is flat.
  int get band;

  /// Whether surfaces have light and dark edges.
  bool get bevels;

  /// Whether cards, menus and dialogs have light at the top.
  bool get light;

  /// The height of cards, menus and dialogs above the page, in art pixels; 0 is
  /// flat.
  int get drop;

  /// The style that gives it to one component, as [PixelButton.style], or to
  /// one kind, as [PixelThemeData.buttonStyle].
  PixelStyle asStyle();

  /// Between [a] and [b], in whole art pixels. [bevels] and [light] change in
  /// the middle.
  static PixelRelief lerp(PixelRelief a, PixelRelief b, double t) {
    if (identical(a, b) || t <= 0) return a;
    if (t >= 1) return b;
    final near = t < 0.5 ? a : b;
    return PixelRelief(
      band: (a.band + (b.band - a.band) * t).round(),
      bevels: near.bevels,
      light: near.light,
      drop: (a.drop + (b.drop - a.drop) * t).round(),
    );
  }
}

PixelStyle _reliefStyle(PixelRelief relief) =>
    PixelStyle(slots: {PixelStyleSlots.relief: WidgetStatePropertyAll(relief)});

class _PixelRelief with Diagnosticable implements PixelRelief {
  const _PixelRelief({
    this.band = 2,
    this.bevels = true,
    this.light = true,
    this.drop = 2,
  }) : assert(band >= 0),
       assert(drop >= 0);

  @override
  final int band;

  @override
  final bool bevels;

  @override
  final bool light;

  @override
  final int drop;

  @override
  PixelStyle asStyle() => _reliefStyle(this);

  @override
  bool operator ==(Object other) =>
      other is _PixelRelief &&
      other.band == band &&
      other.bevels == bevels &&
      other.light == light &&
      other.drop == drop;

  @override
  int get hashCode => Object.hash(band, bevels, light, drop);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('band', band))
      ..add(FlagProperty('bevels', value: bevels, ifFalse: 'no bevels'))
      ..add(FlagProperty('light', value: light, ifFalse: 'no light'))
      ..add(IntProperty('drop', drop));
  }
}
