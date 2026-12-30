/// The theme: colours, text styles, corners, sizes, decoration and animations.
library;

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'fonts.dart';
import 'merge.dart';
import 'ornaments.dart';

/// How the corners of cards, dialogs and sheets are cut.
enum LacquerStep {
  /// Two square steps. This is the default.
  setback,

  /// One square step.
  notch,

  /// A straight cut across the corner.
  clip,
}

/// The style of a component. What you leave out comes from the theme.
///
/// A component uses `backgroundColor`, `foregroundColor`, `side`, `shape`,
/// `borderRadius`, `corners`, `padding`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle` and `iconSize`. Where that differs, its `style`
/// says so.
///
/// ```dart
/// const LacquerStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)))
/// ```
typedef LacquerStyle = RawStyle;

/// What a tag, a banner or a status means, which decides its colour.
enum LacquerTone {
  /// Nothing special.
  neutral,

  /// Information.
  info,

  /// Something that is done.
  success,

  /// A warning.
  warning,

  /// An error, or something that is late.
  danger,
}

/// How compact the controls are. It is ui_core's [RawDensity].
typedef LacquerDensity = RawDensity;

/// The colours of the theme.
///
/// [metal] is for lines, frames and knobs, and [lacquer] for what is selected.
/// Text is in [text], or in [textMuted] when it matters less.
@immutable
class LacquerColors with Diagnosticable {
  /// Colours with every value given.
  const LacquerColors({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.raised,
    required this.sunk,
    required this.line,
    required this.lineStrong,
    required this.text,
    required this.textMuted,
    required this.textDisabled,
    required this.disabled,
    required this.accent,
    required this.metal,
    required this.lacquer,
    required this.onLacquer,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    Color? eggshell,
    Color? ebony,
    Color? shagreen,
    Color? focusOverlay,
    Color? onMetal,
    Color? lineOnLacquer,
    Color? textOutsideMonth,
  }) : _eggshellOverride = eggshell,
       _ebonyOverride = ebony,
       _shagreenOverride = shagreen,
       _focusOverlayOverride = focusOverlay,
       _onMetalOverride = onMetal,
       _lineOnLacquerOverride = lineOnLacquer,
       _textOutsideMonthOverride = textOutsideMonth;

  /// The dark colours.
  static const LacquerColors dark = LacquerColors(
    brightness: Brightness.dark,
    background: Color(0xFF0C0B0A),
    surface: Color(0xFF15120F),
    raised: Color(0xFF1F1A15),
    sunk: Color(0xFF080707),
    line: Color(0xFF2C251D),
    lineStrong: Color(0xFF8C6A2E),
    text: Color(0xFFEFE7D7),
    textMuted: Color(0xFFB9AB94),
    textDisabled: Color(0xFF5F574D),
    disabled: Color(0xFF241F1A),
    accent: Color(0xFFE0C084),
    metal: Color(0xFFC9A35B),
    lacquer: Color(0xFFB23A24),
    onLacquer: Color(0xFFF6ECDB),
    info: Color(0xFF9DBDF0),
    success: Color(0xFF9CC2A8),
    warning: Color(0xFFE8B866),
    danger: Color(0xFFF2848A),
    onDanger: Color(0xFF1C0607),
    textOutsideMonth: Color(0xFF6D655A),
  );

  /// The light colours.
  static const LacquerColors light = LacquerColors(
    brightness: Brightness.light,
    background: Color(0xFFEFE5D1),
    surface: Color(0xFFF8F2E5),
    raised: Color(0xFFFCF8EF),
    sunk: Color(0xFFFBF7EE),
    line: Color(0xFFD9CBB0),
    lineStrong: Color(0xFF866529),
    text: Color(0xFF1C1510),
    textMuted: Color(0xFF5A4B3B),
    textDisabled: Color(0xFF9A8F80),
    disabled: Color(0xFFE2D9C6),
    accent: Color(0xFF6A4F1E),
    metal: Color(0xFF866529),
    lacquer: Color(0xFF982C1C),
    onLacquer: Color(0xFFFFF4E6),
    info: Color(0xFF2D5C9E),
    success: Color(0xFF3B6A4E),
    warning: Color(0xFF9A4D0E),
    danger: Color(0xFF982C1C),
    onDanger: Color(0xFFFFFFFF),
    textOutsideMonth: Color(0xFF8D8274),
  );

  /// Colours for [brightness] from your own: [background] for the page, [metal]
  /// for lines and frames, and [lacquer] for what is selected.
  ///
  /// The three are used as given, and the other colours follow from them. One
  /// that you leave out is Art Deco's.
  ///
  /// ```dart
  /// LacquerColors.from(brightness: Brightness.dark, background: const Color(0xFF14213D), metal: const Color(0xFFB0A080))
  /// ```
  factory LacquerColors.from({
    required Brightness brightness,
    Color? background,
    Color? metal,
    Color? lacquer,
  }) {
    var c = brightness == Brightness.dark ? dark : light;
    if (background != null) c = _onGround(c, background);
    if (lacquer != null) {
      c = c.copyWith(
        lacquer: lacquer,
        onLacquer: RawPalette.mostReadable(
          [c.onLacquer, LacquerColors.light.text],
          on: [lacquer],
        ),
      );
    }
    if (metal != null) {
      c = c.copyWith(
        metal: metal,
        accent: metal,
        lineStrong: _strongLine(c, metal),
        onMetal: RawPalette.mostReadable(
          [
            c.onMetal,
            brightness == Brightness.dark
                ? LacquerColors.light.onMetal
                : LacquerColors.dark.onMetal,
          ],
          on: [metal],
        ),
      );
    }
    return c;
  }

  // The border of an empty control in [metal]: as far in tone from it as [own]'s
  // from its brass, and at least as clear on its lacquer as [own]'s.
  static Color _strongLine(LacquerColors own, Color metal) {
    final given = RawHct.fromColor(metal);
    final line = RawHct.fromColor(own.lineStrong).tone;
    final tone = given.tone + line - RawHct.fromColor(own.metal).tone;
    final clearer = own.brightness == Brightness.dark
        ? math.max(tone, line)
        : math.min(tone, line);
    return given.withTone(clearer.clamp(0.0, 100.0)).toColor();
  }

  // [own] moved onto [ground]: each lacquer and hairline its own step of tone
  // from the page in the ground's hue and chroma; each ink in its own hue,
  // as far in tone from the page as it stands from [own]'s.
  static LacquerColors _onGround(LacquerColors own, Color ground) {
    final page = ground.withValues(alpha: 1);
    final tones = RawNeutralTones.of(page, darkChroma: double.infinity);
    final from = RawNeutralTones.of(own.background).ownTone;
    Color step(Color c) =>
        tones.tone(tones.ownTone + RawNeutralTones.of(c).ownTone - from);
    final shift = tones.ownTone - from;
    Color ink(Color c) {
      final hct = RawHct.fromColor(c);
      return hct.withTone((hct.tone + shift).clamp(0.0, 100.0)).toColor();
    }

    final danger = ink(own.danger);
    return own.copyWith(
      background: page,
      surface: step(own.surface),
      raised: step(own.raised),
      sunk: step(own.sunk),
      line: step(own.line),
      lineStrong: ink(own.lineStrong),
      disabled: step(own.disabled),
      text: ink(own.text),
      textMuted: ink(own.textMuted),
      textDisabled: step(own.textDisabled),
      textOutsideMonth: step(own.textOutsideMonth),
      accent: ink(own.accent),
      info: ink(own.info),
      success: ink(own.success),
      warning: ink(own.warning),
      danger: danger,
      onDanger: RawPalette.mostReadable([own.onDanger, own.text], on: [danger]),
    );
  }

  /// Light or dark.
  final Brightness brightness;

  /// The background of the page.
  final Color background;

  /// The background of cards, lists and bars.
  final Color surface;

  /// The background of dialogs, sheets, menus and toasts.
  final Color raised;

  /// The background of fields and checkboxes.
  final Color sunk;

  /// A thin line, such as between two rows.
  final Color line;

  /// The border of an empty control, such as a field.
  final Color lineStrong;

  /// Text and icons.
  final Color text;

  /// Secondary text, such as a hint.
  final Color textMuted;

  /// Text and icons of a disabled control.
  final Color textDisabled;

  /// The background of a disabled control.
  final Color disabled;

  /// The metal colour for text and icons, such as a text button.
  final Color accent;

  /// The metal colour: lines, frames and knobs, and in dark mode the main
  /// button.
  final Color metal;

  /// The background of what is selected, such as a tab, and in light mode the
  /// main button.
  final Color lacquer;

  /// Text and icons on [lacquer].
  final Color onLacquer;

  /// Information.
  final Color info;

  /// Something that is done.
  final Color success;

  /// A warning.
  final Color warning;

  /// An error, or something destructive.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// Text and icons on [metal].
  Color get onMetal =>
      _onMetalOverride ??
      (brightness == Brightness.dark
          ? const Color(0xFF1A120A)
          : const Color(0xFFFFF7E8));
  final Color? _onMetalOverride;

  /// Lines on [lacquer].
  Color get lineOnLacquer =>
      _lineOnLacquerOverride ??
      (brightness == Brightness.dark ? metalLight : onLacquer);
  final Color? _lineOnLacquerOverride;

  /// A day of another month in a calendar; [textDisabled] unless you set it.
  Color get textOutsideMonth => _textOutsideMonthOverride ?? textDisabled;
  final Color? _textOutsideMonthOverride;

  /// A lighter [metal], for the top of a metal surface.
  Color get metalLight => Color.lerp(
    const Color(0xFFFFFFFF),
    metal,
    brightness == Brightness.dark ? 0.55 : 0.78,
  )!;

  /// A darker [metal], for the bottom of a metal surface.
  Color get metalDark => Color.lerp(
    const Color(0xFF000000),
    metal,
    brightness == Brightness.dark ? 0.8 : 0.82,
  )!;

  /// The thin line inside the border of a component.
  Color get inlay => metal.withValues(alpha: 0.5);

  /// The thin line inside the border of a component in [metal].
  Color get inlayOnMetal => brightness == Brightness.dark
      ? const Color(0xFF120C08).withValues(alpha: 0.55)
      : onMetal.withValues(alpha: 0.85);

  /// The colour over the background of a field with the focus.
  Color get focusOverlay =>
      _focusOverlayOverride ??
      (brightness == Brightness.dark
          ? metal
          : Color.lerp(metal, const Color(0xFFF0B93C), 0.55)!);

  /// The background of a selected row.
  Color get chosen => brightness == Brightness.dark
      ? raised
      : Color.lerp(background, text, 0.08)!;

  /// An ivory colour, such as for `LacquerEggshellBand`.
  Color get eggshell =>
      _eggshellOverride ??
      (brightness == Brightness.dark
          ? const Color(0xFFECE3CF)
          : const Color(0xFFF6F0E2));

  // The palette's own eggshell, ebony, shagreen and polish; null, Laque
  // noire's.
  final Color? _eggshellOverride;
  final Color? _ebonyOverride;
  final Color? _shagreenOverride;
  final Color? _focusOverlayOverride;

  /// Two darker shades of [eggshell], and the colour between the pieces of the
  /// mosaic.
  (Color, Color, Color) get eggshellMosaic => _eggshellOverride != null
      ? (
          Color.lerp(eggshell, ebony, 0.04)!,
          Color.lerp(eggshell, ebony, 0.08)!,
          ebony,
        )
      : brightness == Brightness.dark
      ? (
          const Color(0xFFE3D8C0),
          const Color(0xFFD9CCB0),
          const Color(0xFF0A0908),
        )
      : (
          const Color(0xFFEDE3CE),
          const Color(0xFFE3D6BA),
          const Color(0xFF1C1510),
        );

  /// A grey-green, such as for a switch that is on.
  Color get shagreen =>
      _shagreenOverride ??
      (brightness == Brightness.dark
          ? const Color(0xFF7FA08A)
          : const Color(0xFF4B6C58));

  /// A dark brown, such as for a switch that is off.
  Color get ebony =>
      _ebonyOverride ??
      (brightness == Brightness.dark
          ? const Color(0xFF1B130D)
          : const Color(0xFF1C1510));

  /// The grain in [ebony], a little lighter.
  Color get ebonyGrain => _ebonyOverride != null
      ? Color.lerp(_ebonyOverride, metal, 0.16)!
      : brightness == Brightness.dark
      ? const Color(0xFF3A2718)
      : const Color(0xFF3D2A1B);

  /// The red mark at the end of a field with an error.
  Color get seal => brightness == Brightness.dark
      ? const Color(0xFFB8402C)
      : const Color(0xFFA8321F);

  /// The light and the dark shade of a selected radio button.
  (Color, Color) get stone => (
    Color.lerp(lacquer, const Color(0xFFFFFFFF), 0.38)!,
    Color.lerp(lacquer, const Color(0xFF000000), 0.42)!,
  );

  /// The background and the text of a main button for something destructive.
  (Color, Color) get dangerFill => brightness == Brightness.dark
      ? (const Color(0xFF8F2A1C), const Color(0xFFFFF4EE))
      : (Color.lerp(danger, const Color(0xFF000000), 0.38)!, onDanger);

  /// The colour over the page behind a dialog or a sheet.
  Color get scrim => brightness == Brightness.dark
      ? const Color(0xA8000000)
      : text.withValues(alpha: 0.42);

  /// The light across the top of a large surface.
  Color get sheen => brightness == Brightness.dark
      ? const Color(0x0BFFF5E6)
      : const Color(0x8CFFFFFF);

  /// A copy with the given colours replaced.
  LacquerColors copyWith({
    Color? background,
    Color? surface,
    Color? raised,
    Color? sunk,
    Color? line,
    Color? lineStrong,
    Color? text,
    Color? textMuted,
    Color? textDisabled,
    Color? disabled,
    Color? accent,
    Color? metal,
    Color? lacquer,
    Color? onLacquer,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? eggshell,
    Color? ebony,
    Color? shagreen,
    Color? focusOverlay,
    Color? onMetal,
    Color? lineOnLacquer,
    Color? textOutsideMonth,
  }) => LacquerColors(
    brightness: brightness,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    raised: raised ?? this.raised,
    sunk: sunk ?? this.sunk,
    line: line ?? this.line,
    lineStrong: lineStrong ?? this.lineStrong,
    text: text ?? this.text,
    textMuted: textMuted ?? this.textMuted,
    textDisabled: textDisabled ?? this.textDisabled,
    disabled: disabled ?? this.disabled,
    accent: accent ?? this.accent,
    metal: metal ?? this.metal,
    lacquer: lacquer ?? this.lacquer,
    onLacquer: onLacquer ?? this.onLacquer,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    eggshell: eggshell ?? _eggshellOverride,
    ebony: ebony ?? _ebonyOverride,
    shagreen: shagreen ?? _shagreenOverride,
    focusOverlay: focusOverlay ?? _focusOverlayOverride,
    onMetal: onMetal ?? _onMetalOverride,
    lineOnLacquer: lineOnLacquer ?? _lineOnLacquerOverride,
    textOutsideMonth: textOutsideMonth ?? _textOutsideMonthOverride,
  );

  /// Between [a] and [b] at [t].
  static LacquerColors lerp(LacquerColors a, LacquerColors b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return LacquerColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      background: l(a.background, b.background),
      surface: l(a.surface, b.surface),
      raised: l(a.raised, b.raised),
      sunk: l(a.sunk, b.sunk),
      line: l(a.line, b.line),
      lineStrong: l(a.lineStrong, b.lineStrong),
      text: l(a.text, b.text),
      textMuted: l(a.textMuted, b.textMuted),
      textDisabled: l(a.textDisabled, b.textDisabled),
      disabled: l(a.disabled, b.disabled),
      accent: l(a.accent, b.accent),
      metal: l(a.metal, b.metal),
      lacquer: l(a.lacquer, b.lacquer),
      onLacquer: l(a.onLacquer, b.onLacquer),
      info: l(a.info, b.info),
      success: l(a.success, b.success),
      warning: l(a.warning, b.warning),
      danger: l(a.danger, b.danger),
      onDanger: l(a.onDanger, b.onDanger),
      eggshell: a._eggshellOverride == null && b._eggshellOverride == null
          ? null
          : l(a.eggshell, b.eggshell),
      ebony: a._ebonyOverride == null && b._ebonyOverride == null
          ? null
          : l(a.ebony, b.ebony),
      shagreen: a._shagreenOverride == null && b._shagreenOverride == null
          ? null
          : l(a.shagreen, b.shagreen),
      focusOverlay:
          a._focusOverlayOverride == null && b._focusOverlayOverride == null
          ? null
          : l(a.focusOverlay, b.focusOverlay),
      onMetal: a._onMetalOverride == null && b._onMetalOverride == null
          ? null
          : l(a.onMetal, b.onMetal),
      lineOnLacquer:
          a._lineOnLacquerOverride == null && b._lineOnLacquerOverride == null
          ? null
          : l(a.lineOnLacquer, b.lineOnLacquer),
      textOutsideMonth:
          a._textOutsideMonthOverride == null &&
              b._textOutsideMonthOverride == null
          ? null
          : l(a.textOutsideMonth, b.textOutsideMonth),
    );
  }

  List<Object?> get _all => [
    brightness,
    background,
    surface,
    raised,
    sunk,
    line,
    lineStrong,
    text,
    textMuted,
    textDisabled,
    disabled,
    accent,
    metal,
    lacquer,
    onLacquer,
    info,
    success,
    warning,
    danger,
    onDanger,
    _eggshellOverride,
    _ebonyOverride,
    _shagreenOverride,
    _focusOverlayOverride,
    _onMetalOverride,
    _lineOnLacquerOverride,
    _textOutsideMonthOverride,
  ];

  @override
  bool operator ==(Object other) =>
      other is LacquerColors && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('background', background))
      ..add(ColorProperty('metal', metal))
      ..add(ColorProperty('text', text));
  }
}

/// The text styles: Marcellus for titles and numbers, Jost for other text, and
/// Amiri for Arabic.
@immutable
class LacquerTextTheme with Diagnosticable {
  /// Text styles with every value given.
  const LacquerTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.secondary,
    required this.label,
    required this.button,
    required this.figure,
    this.typeface = jost,
    this.displayTypeface = marcellus,
  });

  /// The font for text: Jost, with Amiri for Arabic. The package contains both.
  static const RawTypeface jost = RawTypeface(
    family: lacquerTextFamily,
    package: lacquerFontPackage,
    fallback: [lacquerArabicFamily],
    capHeight: lacquerCapHeightFactor,
  );

  /// The font for titles and numbers: Marcellus, with Amiri for Arabic. The
  /// package contains both.
  static const RawTypeface marcellus = RawTypeface(
    family: lacquerDisplayFamily,
    package: lacquerFontPackage,
    fallback: [lacquerArabicFamily],
    capHeight: lacquerCapHeightFactor,
  );

  /// Art Deco's text styles in the text colours of [colors].
  ///
  /// [text] is the font for text, Jost when null. [display] is the font for
  /// titles and numbers; when null it is [text], or Marcellus when that is null
  /// too.
  ///
  /// ```dart
  /// LacquerTextTheme.from(LacquerColors.dark, text: const RawTypeface(family: 'Inter', capHeight: 0.727), display: LacquerTextTheme.marcellus)
  /// ```
  factory LacquerTextTheme.from(
    LacquerColors colors, {
    RawTypeface? text,
    RawTypeface? display,
  }) {
    final words = text ?? jost;
    final titles = display ?? text ?? marcellus;
    TextStyle s(
      RawTypeface face,
      double size,
      double height, {
      FontWeight weight = FontWeight.w400,
      double spacing = 0,
      Color? color,
    }) {
      // The family and its fallbacks as Flutter registers them, and no `package:`
      // on the styles: a style keeps its package under another (TextStyle.merge),
      // which would put it before an app's own family.
      final names = TextStyle(
        fontFamily: face.family,
        package: face.package,
        fontFamilyFallback: face.fallback.isEmpty ? null : face.fallback,
      );
      return TextStyle(
        inherit: false,
        fontFamily: names.fontFamily,
        fontFamilyFallback: rawWithKeySigns(names.fontFamilyFallback),
        fontSize: size,
        height: height,
        fontWeight: weight,
        letterSpacing: spacing,
        color: color ?? colors.text,
        textBaseline: TextBaseline.alphabetic,
        leadingDistribution: TextLeadingDistribution.even,
        decoration: TextDecoration.none,
      );
    }

    return LacquerTextTheme(
      display: s(titles, 30, 1.2, spacing: 0.6),
      title: s(titles, 22, 1.25, spacing: 0.44),
      heading: s(titles, 18, 1.3, spacing: 0.36),
      body: s(words, 15, 1.45),
      secondary: s(words, 13.5, 1.4, color: colors.textMuted),
      label: s(
        words,
        11.5,
        1.3,
        weight: FontWeight.w600,
        spacing: 1.84,
        color: colors.textMuted,
      ),
      button: s(words, 13.5, 1.2, weight: FontWeight.w500, spacing: 1.35),
      figure: s(
        titles,
        38,
        1.1,
      ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
      typeface: words,
      displayTypeface: titles,
    );
  }

  /// The font of [body], [secondary], [label] and [button], used to centre
  /// them. The styles name their font themselves.
  final RawTypeface typeface;

  /// The font of [display], [title], [heading] and [figure], used to centre
  /// them. The styles name their font themselves.
  final RawTypeface displayTypeface;

  /// The title of a page.
  final TextStyle display;

  /// The title of a bar, a dialog or a sheet.
  final TextStyle title;

  /// The heading of a card.
  final TextStyle heading;

  /// Text to read.
  final TextStyle body;

  /// Secondary text.
  final TextStyle secondary;

  /// A label above a section, a field or a table. The component writes it in
  /// capitals.
  final TextStyle label;

  /// The label of a button. The component writes it in capitals.
  final TextStyle button;

  /// A number that matters, such as an amount.
  final TextStyle figure;

  /// A copy with the given styles replaced.
  ///
  /// ```dart
  /// LacquerThemeData.dark().textTheme.copyWith(body: const TextStyle(fontSize: 16))
  /// ```
  LacquerTextTheme copyWith({
    TextStyle? display,
    TextStyle? title,
    TextStyle? heading,
    TextStyle? body,
    TextStyle? secondary,
    TextStyle? label,
    TextStyle? button,
    TextStyle? figure,
    RawTypeface? typeface,
    RawTypeface? displayTypeface,
  }) => LacquerTextTheme(
    typeface: typeface ?? this.typeface,
    displayTypeface: displayTypeface ?? this.displayTypeface,
    display: display ?? this.display,
    title: title ?? this.title,
    heading: heading ?? this.heading,
    body: body ?? this.body,
    secondary: secondary ?? this.secondary,
    label: label ?? this.label,
    button: button ?? this.button,
    figure: figure ?? this.figure,
  );

  /// These styles with [other] over them; null changes nothing.
  LacquerTextTheme merge(LacquerTextTheme? other) => other == null
      ? this
      : LacquerTextTheme(
          typeface: other.typeface,
          displayTypeface: other.displayTypeface,
          display: display.merge(other.display),
          title: title.merge(other.title),
          heading: heading.merge(other.heading),
          body: body.merge(other.body),
          secondary: secondary.merge(other.secondary),
          label: label.merge(other.label),
          button: button.merge(other.button),
          figure: figure.merge(other.figure),
        );

  /// These styles without extra space between the letters, for scripts whose
  /// letters join, such as Arabic.
  ///
  /// [LacquerTheme.of] uses them for right-to-left text.
  LacquerTextTheme get untracked {
    TextStyle u(TextStyle s) => s.copyWith(letterSpacing: 0);
    return LacquerTextTheme(
      typeface: typeface,
      displayTypeface: displayTypeface,
      display: u(display),
      title: u(title),
      heading: u(heading),
      body: u(body),
      secondary: u(secondary),
      label: u(label),
      button: u(button),
      figure: u(figure),
    );
  }

  /// Between [a] and [b] at [t].
  static LacquerTextTheme lerp(
    LacquerTextTheme a,
    LacquerTextTheme b,
    double t,
  ) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    TextStyle l(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return LacquerTextTheme(
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      displayTypeface: RawTypeface.lerp(
        a.displayTypeface,
        b.displayTypeface,
        t,
      ),
      display: l(a.display, b.display),
      title: l(a.title, b.title),
      heading: l(a.heading, b.heading),
      body: l(a.body, b.body),
      secondary: l(a.secondary, b.secondary),
      label: l(a.label, b.label),
      button: l(a.button, b.button),
      figure: l(a.figure, b.figure),
    );
  }

  /// These styles with [from]'s two text colours replaced by [to]'s. Everything
  /// else stays.
  LacquerTextTheme _recoloured(LacquerColors from, LacquerColors to) {
    TextStyle on(TextStyle style, {bool quiet = false}) =>
        switch (style.color) {
          final c when c == from.text && !(quiet && c == from.textMuted) =>
            style.copyWith(color: to.text),
          final c when c == from.textMuted => style.copyWith(
            color: to.textMuted,
          ),
          _ => style,
        };
    return LacquerTextTheme(
      display: on(display),
      title: on(title),
      heading: on(heading),
      body: on(body),
      secondary: on(secondary, quiet: true),
      label: on(label, quiet: true),
      button: on(button),
      figure: on(figure),
      typeface: typeface,
      displayTypeface: displayTypeface,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerTextTheme &&
      other.typeface == typeface &&
      other.displayTypeface == displayTypeface &&
      other.display == display &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.secondary == secondary &&
      other.label == label &&
      other.button == button &&
      other.figure == figure;

  @override
  int get hashCode => Object.hash(
    display,
    title,
    heading,
    body,
    secondary,
    label,
    button,
    figure,
    typeface,
    displayTypeface,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'typeface',
          typeface,
          defaultValue: jost,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'displayTypeface',
          displayTypeface,
          defaultValue: marcellus,
        ),
      )
      ..add(DiagnosticsProperty<TextStyle>('body', body));
  }
}

/// The sizes of the controls.
///
/// ```dart
/// LacquerThemeData.dark().copyWith(metrics: LacquerMetrics.standard.copyWith(controlHeight: 48))
/// ```
@immutable
class LacquerMetrics with Diagnosticable {
  /// Art Deco's sizes, unless you give others.
  const LacquerMetrics({
    this.controlHeight = 44,
    this.chipHeight = 32,
    this.inlayInset = 3,
    this.checkbox = 22,
    this.radio = 22,
    this.switchTrack = const Size(50, 28),
    this.knob = 22,
    this.knobStop = 3,
    this.readingWidth = 680,
  });

  /// Art Deco's sizes.
  static const LacquerMetrics standard = LacquerMetrics();

  /// The height of a button, a field and a select: 44.
  final double controlHeight;

  /// The height of a chip and a segment: 32.
  final double chipHeight;

  /// How far the line inside a border is from the edge: 3.
  final double inlayInset;

  /// The size of a checkbox: 22.
  final double checkbox;

  /// The size of a radio button: 22.
  final double radio;

  /// The size of the track of a switch: 50 by 28.
  final Size switchTrack;

  /// The size of the knob of a switch and a slider: 22.
  final double knob;

  /// The space between the knob of a switch and the end of its track: 3.
  final double knobStop;

  /// The largest width for text to read, for your own pages: 680. No component
  /// uses it.
  final double readingWidth;

  /// A copy with the given sizes replaced.
  LacquerMetrics copyWith({
    double? controlHeight,
    double? chipHeight,
    double? inlayInset,
    double? checkbox,
    double? radio,
    Size? switchTrack,
    double? knob,
    double? knobStop,
    double? readingWidth,
  }) => LacquerMetrics(
    controlHeight: controlHeight ?? this.controlHeight,
    chipHeight: chipHeight ?? this.chipHeight,
    inlayInset: inlayInset ?? this.inlayInset,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTrack: switchTrack ?? this.switchTrack,
    knob: knob ?? this.knob,
    knobStop: knobStop ?? this.knobStop,
    readingWidth: readingWidth ?? this.readingWidth,
  );

  /// Between [a] and [b] at [t].
  static LacquerMetrics lerp(LacquerMetrics a, LacquerMetrics b, double t) {
    if (identical(a, b)) return a;
    double l(double x, double y) => lerpDouble(x, y, t)!;
    return LacquerMetrics(
      controlHeight: l(a.controlHeight, b.controlHeight),
      chipHeight: l(a.chipHeight, b.chipHeight),
      inlayInset: l(a.inlayInset, b.inlayInset),
      checkbox: l(a.checkbox, b.checkbox),
      radio: l(a.radio, b.radio),
      switchTrack: Size.lerp(a.switchTrack, b.switchTrack, t)!,
      knob: l(a.knob, b.knob),
      knobStop: l(a.knobStop, b.knobStop),
      readingWidth: l(a.readingWidth, b.readingWidth),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerMetrics &&
      other.controlHeight == controlHeight &&
      other.chipHeight == chipHeight &&
      other.inlayInset == inlayInset &&
      other.checkbox == checkbox &&
      other.radio == radio &&
      other.switchTrack == switchTrack &&
      other.knob == knob &&
      other.knobStop == knobStop &&
      other.readingWidth == readingWidth;

  @override
  int get hashCode => Object.hash(
    controlHeight,
    chipHeight,
    inlayInset,
    checkbox,
    radio,
    switchTrack,
    knob,
    knobStop,
    readingWidth,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    const d = standard;
    properties
      ..add(
        DoubleProperty(
          'controlHeight',
          controlHeight,
          defaultValue: d.controlHeight,
        ),
      )
      ..add(
        DoubleProperty('chipHeight', chipHeight, defaultValue: d.chipHeight),
      )
      ..add(
        DoubleProperty('inlayInset', inlayInset, defaultValue: d.inlayInset),
      )
      ..add(DoubleProperty('checkbox', checkbox, defaultValue: d.checkbox))
      ..add(DoubleProperty('radio', radio, defaultValue: d.radio))
      ..add(
        DiagnosticsProperty<Size>(
          'switchTrack',
          switchTrack,
          defaultValue: d.switchTrack,
        ),
      )
      ..add(DoubleProperty('knob', knob, defaultValue: d.knob))
      ..add(DoubleProperty('knobStop', knobStop, defaultValue: d.knobStop))
      ..add(
        DoubleProperty(
          'readingWidth',
          readingWidth,
          defaultValue: d.readingWidth,
        ),
      );
  }
}

/// Art Deco's spacing, on a 4 px grid.
abstract final class LacquerSpacing {
  /// 2: the smallest step.
  static const double hairline = 2;

  /// 4: between the destinations of a side navigation.
  static const double tight = 4;

  /// 8: between buttons in a row.
  static const double small = 8;

  /// 12: between an icon and its text.
  static const double medium = 12;

  /// 16: the page margin on a phone.
  static const double regular = 16;

  /// 24: the page margin on a tablet, and between the fields of a form.
  static const double large = 24;

  /// 32: the page margin on a desktop, and between groups on a page.
  static const double extraLarge = 32;

  /// 48: below the last thing on a page that scrolls.
  static const double huge = 48;

  /// The page margin for a window [width] wide: 16 on a phone, 24 on a tablet,
  /// 32 on a desktop.
  static double pageMargin(double width) => width >= 1024
      ? extraLarge
      : width >= 600
      ? large
      : regular;
}

/// The animations. With Reduce Motion on, springs don't bounce; [off] has no
/// animations at all.
///
/// ```dart
/// LacquerThemeData.dark().copyWith(motion: LacquerMotion.off)
/// ```
@immutable
class LacquerMotion with Diagnosticable {
  /// The animations, each of which can be replaced.
  const LacquerMotion({
    this.hover = const RawMotion.spring(dampingRatio: 1, stiffness: 380),
    this.press = const RawMotion.spring(dampingRatio: 1, stiffness: 1600),
    this.release = const RawMotion.spring(dampingRatio: 1, stiffness: 1500),
    this.toggle = const RawMotion.spring(dampingRatio: 0.9, stiffness: 520),
    this.baton = const RawMotion.spring(dampingRatio: 0.86, stiffness: 280),
    this.focus = const RawMotion.spring(dampingRatio: 1, stiffness: 330),
    this.colour = const RawMotion.spring(dampingRatio: 1, stiffness: 500),
    this.panel = const RawMotion.spring(dampingRatio: 1, stiffness: 320),
    this.theme = const RawMotion.spring(dampingRatio: 1, stiffness: 125),
  });

  /// Art Deco's animations.
  static const LacquerMotion standard = LacquerMotion();

  /// No animations.
  static const LacquerMotion off = LacquerMotion(
    hover: RawMotion.none,
    press: RawMotion.none,
    release: RawMotion.none,
    toggle: RawMotion.none,
    baton: RawMotion.none,
    focus: RawMotion.none,
    colour: RawMotion.none,
    panel: RawMotion.none,
    theme: RawMotion.none,
  );

  /// The animations of the theme at [context].
  static LacquerMotion of(BuildContext context) =>
      LacquerTheme.of(context).motion;

  /// For a component under the mouse pointer.
  final RawMotion hover;

  /// For a button that is pressed.
  final RawMotion press;

  /// For a button that is released.
  final RawMotion release;

  /// For a switch or a checkbox that changes.
  final RawMotion toggle;

  /// For the selection as it moves to another tab.
  final RawMotion baton;

  /// For the focus that appears.
  final RawMotion focus;

  /// For a change of colour.
  final RawMotion colour;

  /// For a dialog, a sheet or a panel that opens or closes.
  final RawMotion panel;

  /// For a change of theme, in an [AnimatedLacquerTheme].
  final RawMotion theme;

  /// [motion] as a spring, which takes about as long as it.
  static ({double dampingRatio, double stiffness}) springOf(RawMotion motion) =>
      switch (motion) {
        RawSpringMotion(:final dampingRatio, :final stiffness) => (
          dampingRatio: dampingRatio,
          stiffness: stiffness,
        ),
        RawTimedMotion(:final duration) => (
          dampingRatio: 1,
          stiffness: duration <= Duration.zero
              ? 1e6
              : math.pow(6.64 / (duration.inMicroseconds / 1e6), 2).toDouble(),
        ),
        _ => (dampingRatio: 1, stiffness: 1e6),
      };

  /// [hover] as a spring.
  ({double dampingRatio, double stiffness}) get hoverSpring => springOf(hover);

  /// [press] as a spring.
  ({double dampingRatio, double stiffness}) get pressSpring => springOf(press);

  /// [release] as a spring.
  ({double dampingRatio, double stiffness}) get releaseSpring =>
      springOf(release);

  /// [toggle] as a spring.
  ({double dampingRatio, double stiffness}) get toggleSpring =>
      springOf(toggle);

  /// [baton] as a spring.
  ({double dampingRatio, double stiffness}) get batonSpring => springOf(baton);

  /// [focus] as a spring.
  ({double dampingRatio, double stiffness}) get focusSpring => springOf(focus);

  /// [colour] as a spring.
  ({double dampingRatio, double stiffness}) get colourSpring =>
      springOf(colour);

  /// [panel] as a spring.
  ({double dampingRatio, double stiffness}) get panelSpring => springOf(panel);

  /// [theme] as a spring.
  ({double dampingRatio, double stiffness}) get themeSpring => springOf(theme);

  /// A copy with the given values replaced.
  LacquerMotion copyWith({
    RawMotion? hover,
    RawMotion? press,
    RawMotion? release,
    RawMotion? toggle,
    RawMotion? baton,
    RawMotion? focus,
    RawMotion? colour,
    RawMotion? panel,
    RawMotion? theme,
  }) => LacquerMotion(
    hover: hover ?? this.hover,
    press: press ?? this.press,
    release: release ?? this.release,
    toggle: toggle ?? this.toggle,
    baton: baton ?? this.baton,
    focus: focus ?? this.focus,
    colour: colour ?? this.colour,
    panel: panel ?? this.panel,
    theme: theme ?? this.theme,
  );

  /// Between [a] and [b] at [t].
  static LacquerMotion lerp(LacquerMotion a, LacquerMotion b, double t) {
    if (identical(a, b)) return a;
    RawMotion l(RawMotion x, RawMotion y) =>
        RawMotion.lerp(x, y, t) ?? (t < 0.5 ? x : y);
    return LacquerMotion(
      hover: l(a.hover, b.hover),
      press: l(a.press, b.press),
      release: l(a.release, b.release),
      toggle: l(a.toggle, b.toggle),
      baton: l(a.baton, b.baton),
      focus: l(a.focus, b.focus),
      colour: l(a.colour, b.colour),
      panel: l(a.panel, b.panel),
      theme: l(a.theme, b.theme),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerMotion &&
      other.hover == hover &&
      other.press == press &&
      other.release == release &&
      other.toggle == toggle &&
      other.baton == baton &&
      other.focus == focus &&
      other.colour == colour &&
      other.panel == panel &&
      other.theme == theme;

  @override
  int get hashCode => Object.hash(
    hover,
    press,
    release,
    toggle,
    baton,
    focus,
    colour,
    panel,
    theme,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<RawMotion>('hover', hover))
      ..add(DiagnosticsProperty<RawMotion>('press', press))
      ..add(DiagnosticsProperty<RawMotion>('release', release))
      ..add(DiagnosticsProperty<RawMotion>('toggle', toggle))
      ..add(DiagnosticsProperty<RawMotion>('baton', baton))
      ..add(DiagnosticsProperty<RawMotion>('focus', focus))
      ..add(DiagnosticsProperty<RawMotion>('colour', colour))
      ..add(DiagnosticsProperty<RawMotion>('panel', panel))
      ..add(DiagnosticsProperty<RawMotion>('theme', theme));
  }
}

/// Draws a pattern of your own in a frame, for [LacquerFrame.custom].
///
/// ```dart
/// class Beads extends LacquerFramePainter { const Beads(); @override Path run(double from, double to, double top, double bottom) { final p = Path(); for (var x = from; x <= to; x += 6) { p.addOval(Rect.fromCircle(center: Offset(x, (top + bottom) / 2), radius: 1)); } return p; } }
/// ```
abstract class LacquerFramePainter {
  /// A constant painter, for subclasses.
  const LacquerFramePainter();

  /// The pattern along one side, from [from] to [to] and between [top] and
  /// [bottom]. It is drawn as a line.
  ///
  /// It goes from the middle of the side to its end; the other half is its
  /// mirror image.
  Path run(double from, double to, double top, double bottom);

  /// The shape at the middle of a side, [x], between [top] and [bottom]. It is
  /// filled. Null, the default, draws none.
  Path? keystone(double x, double top, double bottom) => null;
}

/// The pattern in the border of cards, dialogs and sheets, and below an app
/// bar.
///
/// Each one is two lines with something between them. Set it for the whole app
/// in [LacquerOrnament.frame], or for one component with [LacquerFrameSlots].
///
/// ```dart
/// LacquerOrnament.full.copyWith(frame: LacquerFrame.beading)
/// ```
@immutable
class LacquerFrame {
  const LacquerFrame._(this.name) : painter = null;

  /// A pattern of your own, drawn by [painter].
  const LacquerFrame.custom(LacquerFramePainter this.painter) : name = 'custom';

  /// Its name; `custom` for a pattern of your own.
  final String name;

  /// What draws a pattern of your own; null for the others.
  final LacquerFramePainter? painter;

  /// Two lines, joined by short ones beside each corner. This is the default.
  static const LacquerFrame ribbed = LacquerFrame._('ribbed');

  /// A zigzag, with a diamond at the middle of each side.
  static const LacquerFrame chevron = LacquerFrame._('chevron');

  /// Dots and short lines, with a small plate at the middle of each side.
  static const LacquerFrame pearl = LacquerFrame._('pearl');

  /// A Greek key pattern, with a square at the middle of each side.
  static const LacquerFrame meander = LacquerFrame._('meander');

  /// A rope, with a ring at the middle of each side.
  static const LacquerFrame rope = LacquerFrame._('rope');

  /// Steps that go up and down, with a small stepped tower at the middle of
  /// each side.
  static const LacquerFrame stepped = LacquerFrame._('stepped');

  /// Waves of half circles, with a fan at the middle of each side.
  static const LacquerFrame scallop = LacquerFrame._('scallop');

  /// A close row of dots, with a larger one at the middle of each side.
  static const LacquerFrame beading = LacquerFrame._('beading');

  /// A row of small teeth, with a small plate at the middle of each side.
  static const LacquerFrame dentil = LacquerFrame._('dentil');

  /// Only the two lines, with a fan of rays at the middle of each side.
  static const LacquerFrame sunburst = LacquerFrame._('sunburst');

  /// Only the two lines.
  static const LacquerFrame plain = LacquerFrame._('plain');

  /// A chain of diamonds, with a long one at the middle of each side. It is
  /// wider than most. [LacquerPitch] sets how close together the diamonds are.
  static const LacquerFrame diamondChain = LacquerFrame._('diamondChain');

  /// Pairs of curls, with a cloud at the middle of each side. It is wider than
  /// most. [LacquerPitch] sets how close together the curls are.
  static const LacquerFrame cloudScroll = LacquerFrame._('cloudScroll');

  /// All of Art Deco's patterns, such as for a list to choose from.
  static const List<LacquerFrame> all = [
    ribbed,
    chevron,
    pearl,
    meander,
    rope,
    stepped,
    scallop,
    beading,
    dentil,
    sunburst,
    plain,
    diamondChain,
    cloudScroll,
  ];

  @override
  bool operator ==(Object other) =>
      other is LacquerFrame && other.name == name && other.painter == painter;

  @override
  int get hashCode => Object.hash(name, painter);

  @override
  String toString() => 'LacquerFrame.$name';
}

/// How close together the pattern is, for [LacquerFrame.diamondChain] and
/// [LacquerFrame.cloudScroll].
enum LacquerPitch {
  /// Wide apart, for most surfaces.
  open,

  /// Close together, for a short panel.
  dense,
}

/// The metal piece at each corner of a card, a dialog or a sheet.
///
/// A card in a list or in another card has none, and neither has a surface that
/// is too small for it.
///
/// ```dart
/// LacquerOrnament.full.copyWith(mount: LacquerMount.mitredCap)
/// ```
@immutable
class LacquerMount {
  const LacquerMount._(this.name);

  /// Its name.
  final String name;

  /// No metal piece. This is the default.
  static const LacquerMount none = LacquerMount._('none');

  /// Five leaves that open from the corner.
  static const LacquerMount palmette = LacquerMount._('palmette');

  /// Two metal plates that meet at the corner.
  static const LacquerMount mitredCap = LacquerMount._('mitredCap');

  /// All of them, such as for a list to choose from.
  static const List<LacquerMount> all = [none, palmette, mitredCap];

  @override
  bool operator ==(Object other) => other is LacquerMount && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'LacquerMount.$name';
}

/// How the two lines of a frame are drawn.
///
/// ```dart
/// LacquerOrnament.full.copyWith(structure: LacquerStructure.splitRail)
/// ```
@immutable
class LacquerStructure {
  const LacquerStructure._(this.name);

  /// Its name.
  final String name;

  /// Two whole lines. This is the default.
  static const LacquerStructure standard = LacquerStructure._('standard');

  /// The inner line is open in the middle of each side.
  static const LacquerStructure splitRail = LacquerStructure._('splitRail');

  /// Both of them, such as for a list to choose from.
  static const List<LacquerStructure> all = [standard, splitRail];

  @override
  bool operator ==(Object other) =>
      other is LacquerStructure && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => 'LacquerStructure.$name';
}

/// The frame in a component's style, for cards, panels, dialogs, sheets and app
/// bars.
///
/// What you leave out comes from the component's style in the theme, or else
/// from [LacquerOrnament].
///
/// ```dart
/// LacquerCard(style: const LacquerStyle(slots: {LacquerFrameSlots.mount: WidgetStatePropertyAll(LacquerMount.palmette)}), child: content)
/// ```
abstract final class LacquerFrameSlots {
  /// The pattern, as [LacquerOrnament.frame].
  static const RawStyleSlot<LacquerFrame> frame = RawStyleSlot<LacquerFrame>(
    'lacquer.frame',
  );

  /// How close together the pattern is, as [LacquerOrnament.pitch].
  static const RawStyleSlot<LacquerPitch> pitch = RawStyleSlot<LacquerPitch>(
    'lacquer.pitch',
  );

  /// The metal piece at each corner, as [LacquerOrnament.mount]. An app bar has
  /// none.
  static const RawStyleSlot<LacquerMount> mount = RawStyleSlot<LacquerMount>(
    'lacquer.mount',
  );

  /// How the two lines are drawn, as [LacquerOrnament.structure].
  static const RawStyleSlot<LacquerStructure> structure =
      RawStyleSlot<LacquerStructure>('lacquer.structure');

  /// All four.
  static const List<RawStyleSlot<Object?>> all = [
    frame,
    pitch,
    mount,
    structure,
  ];
}

/// The metal details on the border of small components, such as buttons and
/// fields.
///
/// ```dart
/// LacquerOrnament.full.copyWith(trim: const LacquerTrim(pins: false, secondLine: true))
/// ```
@immutable
class LacquerTrim with Diagnosticable {
  /// A trim with each detail on or off. Without arguments it is [restrained].
  const LacquerTrim({
    this.filet = true,
    this.equerres = true,
    this.pins = true,
    this.ticks = true,
    this.secondLine = false,
    this.inset = 3.5,
  });

  /// All the details, without their second line. This is the default.
  static const LacquerTrim restrained = LacquerTrim();

  /// All the details, with their second line.
  static const LacquerTrim rich = LacquerTrim(secondLine: true);

  /// No details, only the border.
  static const LacquerTrim none = LacquerTrim(
    filet: false,
    equerres: false,
    pins: false,
    ticks: false,
  );

  /// The trims by name, such as for a list to choose from.
  static const Map<String, LacquerTrim> presets = {
    'restrained': restrained,
    'rich': rich,
    'none': none,
  };

  /// The line inside the border of a button or the selected tab, and the lines
  /// of a row.
  final bool filet;

  /// The brackets in the corners of a field, a menu or a toast.
  final bool equerres;

  /// The dots in the corners of a chip, a segment or a checkbox, and at the
  /// ends of a slider.
  final bool pins;

  /// The short lines of a radio button, a switch and a progress bar.
  final bool ticks;

  /// Whether each detail has its second line, as in [rich].
  final bool secondLine;

  /// How far the line inside a border is from the edge.
  final double inset;

  /// Whether all the details are off.
  bool get isNone => !filet && !equerres && !pins && !ticks;

  /// A copy with the given values replaced.
  LacquerTrim copyWith({
    bool? filet,
    bool? equerres,
    bool? pins,
    bool? ticks,
    bool? secondLine,
    double? inset,
  }) => LacquerTrim(
    filet: filet ?? this.filet,
    equerres: equerres ?? this.equerres,
    pins: pins ?? this.pins,
    ticks: ticks ?? this.ticks,
    secondLine: secondLine ?? this.secondLine,
    inset: inset ?? this.inset,
  );

  /// Between [a] and [b] at [t].
  static LacquerTrim lerp(LacquerTrim a, LacquerTrim b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    final s = t < 0.5 ? a : b;
    return s.copyWith(inset: a.inset + (b.inset - a.inset) * t);
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerTrim &&
      other.filet == filet &&
      other.equerres == equerres &&
      other.pins == pins &&
      other.ticks == ticks &&
      other.secondLine == secondLine &&
      other.inset == inset;

  @override
  int get hashCode =>
      Object.hash(filet, equerres, pins, ticks, secondLine, inset);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('filet', value: filet, ifFalse: 'no filet'))
      ..add(FlagProperty('equerres', value: equerres, ifFalse: 'no équerres'))
      ..add(FlagProperty('pins', value: pins, ifFalse: 'no pins'))
      ..add(FlagProperty('ticks', value: ticks, ifFalse: 'no ticks'))
      ..add(FlagProperty('secondLine', value: secondLine, ifTrue: 'rich'))
      ..add(DoubleProperty('inset', inset, defaultValue: 3.5));
  }
}

/// What follows the title of a section.
enum LacquerRule {
  /// Three lines. This is the default.
  speedLines,

  /// One line.
  single,

  /// Two lines.
  doubled,

  /// The theme's frame, as a [LacquerFrameBand] draws it below an app bar.
  fret,

  /// Nothing.
  none,
}

/// The material of a switch.
enum LacquerGrain {
  /// Dark wood when it is off, dotted green leather when it is on. This is the
  /// default.
  ebonyGaluchat,

  /// Dark wood with pieces of eggshell when it is off, dotted green leather
  /// when it is on.
  coquilleDOeuf,

  /// Wood with curled knots when it is off, dotted green leather when it is on.
  amboyna,

  /// Plain colours.
  none,
}

/// The metal of lines, frames and details.
enum LacquerInlay {
  /// The theme's own [LacquerColors.metal]. This is the default.
  brass,

  /// Gold.
  gold,

  /// Silver.
  silver,

  /// Mother-of-pearl: pale in dark mode, grey in light mode.
  nacre;

  /// The colour of the metal for [brightness]; null for [brass], which keeps
  /// the theme's.
  Color? toneFor(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return switch (this) {
      LacquerInlay.brass => null,
      LacquerInlay.gold =>
        dark ? const Color(0xFFD8B24A) : const Color(0xFF8A6914),
      LacquerInlay.silver =>
        dark ? const Color(0xFFC3C8CE) : const Color(0xFF6E747C),
      LacquerInlay.nacre =>
        dark ? const Color(0xFFE3DDD0) : const Color(0xFF878275),
    };
  }
}

/// How much decoration the theme has: [full], [quiet] or [plain], or each kind
/// set by itself.
///
/// ```dart
/// LacquerThemeData(colors: LacquerColors.dark, ornament: LacquerOrnament.quiet)
/// ```
///
/// ```dart
/// LacquerOrnament.full.copyWith(frame: LacquerFrame.pearl, polish: 0.5)
/// ```
@immutable
class LacquerOrnament with Diagnosticable {
  /// Decoration with each kind set by itself. Without arguments it is [full].
  const LacquerOrnament({
    this.frame = LacquerFrame.ribbed,
    this.trim = LacquerTrim.restrained,
    this.rule = LacquerRule.speedLines,
    this.polish = 1,
    this.grain = LacquerGrain.ebonyGaluchat,
    this.inlay = LacquerInlay.brass,
    this.step = LacquerStep.setback,
    this.pitch = LacquerPitch.open,
    this.mount = LacquerMount.none,
    this.structure = LacquerStructure.standard,
  });

  /// All of Art Deco's decoration. This is the default.
  static const LacquerOrnament full = LacquerOrnament();

  /// Less decoration: frames without a pattern, a weaker shine when pressed,
  /// and a switch in plain colours.
  static const LacquerOrnament quiet = LacquerOrnament(
    frame: LacquerFrame.plain,
    polish: 0.5,
    grain: LacquerGrain.none,
  );

  /// Almost no decoration: frames without a pattern, no trim, no lines after a
  /// title and no shine.
  static const LacquerOrnament plain = LacquerOrnament(
    frame: LacquerFrame.plain,
    trim: LacquerTrim.none,
    rule: LacquerRule.none,
    polish: 0,
    grain: LacquerGrain.none,
  );

  /// The three by name, such as for a list to choose from.
  static const Map<String, LacquerOrnament> presets = {
    'full': full,
    'quiet': quiet,
    'plain': plain,
  };

  /// The frame of cards, dialogs and sheets, and the one below an app bar.
  final LacquerFrame frame;

  /// The details on the border of small components.
  final LacquerTrim trim;

  /// What follows the title of a section.
  final LacquerRule rule;

  /// How much a component shines when pressed: 1 is Art Deco's own, more is
  /// brighter, and at 0 it only gets darker.
  final double polish;

  /// The material of a switch.
  final LacquerGrain grain;

  /// The metal of lines, frames and details.
  final LacquerInlay inlay;

  /// How the corners of cards, dialogs and sheets are cut. A `shape` in a style
  /// replaces it.
  final LacquerStep step;

  /// How close together the pattern of [frame] is. Only
  /// [LacquerFrame.diamondChain] and [LacquerFrame.cloudScroll] use it.
  final LacquerPitch pitch;

  /// The metal piece at each corner of a card, a dialog or a sheet.
  final LacquerMount mount;

  /// Whether the inner line of a frame is whole or open in the middle.
  final LacquerStructure structure;

  /// A copy with the given values replaced.
  LacquerOrnament copyWith({
    LacquerFrame? frame,
    LacquerTrim? trim,
    LacquerRule? rule,
    double? polish,
    LacquerGrain? grain,
    LacquerInlay? inlay,
    LacquerStep? step,
    LacquerPitch? pitch,
    LacquerMount? mount,
    LacquerStructure? structure,
  }) => LacquerOrnament(
    frame: frame ?? this.frame,
    trim: trim ?? this.trim,
    rule: rule ?? this.rule,
    polish: polish ?? this.polish,
    grain: grain ?? this.grain,
    inlay: inlay ?? this.inlay,
    step: step ?? this.step,
    pitch: pitch ?? this.pitch,
    mount: mount ?? this.mount,
    structure: structure ?? this.structure,
  );

  /// Between [a] and [b] at [t].
  static LacquerOrnament lerp(LacquerOrnament a, LacquerOrnament b, double t) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    final s = t < 0.5 ? a : b;
    return LacquerOrnament(
      frame: s.frame,
      trim: LacquerTrim.lerp(a.trim, b.trim, t),
      rule: s.rule,
      polish: a.polish + (b.polish - a.polish) * t,
      grain: s.grain,
      inlay: s.inlay,
      step: s.step,
      pitch: s.pitch,
      mount: s.mount,
      structure: s.structure,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerOrnament &&
      other.frame == frame &&
      other.trim == trim &&
      other.rule == rule &&
      other.polish == polish &&
      other.grain == grain &&
      other.inlay == inlay &&
      other.step == step &&
      other.pitch == pitch &&
      other.mount == mount &&
      other.structure == structure;

  @override
  int get hashCode => Object.hash(
    frame,
    trim,
    rule,
    polish,
    grain,
    inlay,
    step,
    pitch,
    mount,
    structure,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LacquerFrame>('frame', frame))
      ..add(DiagnosticsProperty<LacquerTrim>('trim', trim))
      ..add(EnumProperty<LacquerRule>('rule', rule))
      ..add(DoubleProperty('polish', polish))
      ..add(EnumProperty<LacquerGrain>('grain', grain))
      ..add(
        EnumProperty<LacquerInlay>(
          'inlay',
          inlay,
          defaultValue: LacquerInlay.brass,
        ),
      )
      ..add(
        EnumProperty<LacquerStep>(
          'step',
          step,
          defaultValue: LacquerStep.setback,
        ),
      )
      ..add(
        EnumProperty<LacquerPitch>(
          'pitch',
          pitch,
          defaultValue: LacquerPitch.open,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerMount>(
          'mount',
          mount,
          defaultValue: LacquerMount.none,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerStructure>(
          'structure',
          structure,
          defaultValue: LacquerStructure.standard,
        ),
      );
  }
}

/// The theme: colours, text styles, corners, sizes, decoration, and a style for
/// each kind of component.
@immutable
class LacquerThemeData with Diagnosticable {
  /// A theme with [colors]. What you leave out is Art Deco's.
  LacquerThemeData({
    required this.colors,
    LacquerTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    this.buttonStyle,
    this.primaryButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.toggleStyle,
    this.chipStyle,
    this.tagStyle,
    this.tabStyle,
    this.listTileStyle,
    this.cardStyle,
    this.sectionHeaderStyle,
    this.appBarStyle,
    this.navigationStyle,
    this.dialogStyle,
    this.toastStyle,
    this.sliderStyle,
    this.progressStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.menuStyle,
    this.commandPaletteStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.hoverCardStyle,
    this.sheetStyle,
    this.panelStyle,
    this.bannerStyle,
    this.statusViewStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.calendarStyle,
    this.avatarStyle,
    this.badgeStyle,
    this.dividerStyle,
    this.disclosureStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.treeStyle,
    this.timelineStyle,
    this.swapStyle,
    this.animatedRowsStyle,
    this.counterStyle,
    this.arrivingTextStyle,
    this.followEndStyle,
    this.workMarkStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.confirmStyle,
    this.mentionsStyle,
    this.imageViewerStyle,
    this.boardStyle,
    this.chartStyle,
    this.ornament = LacquerOrnament.full,
    this.metrics = LacquerMetrics.standard,
    this.motion = LacquerMotion.standard,
    this.glyphs = lucide,
    this.extensions = RawThemeExtensions.empty,
    this.merges = const LacquerMerges(),
  }) : textTheme = textTheme ?? LacquerTextTheme.from(colors),
       density = density ?? RawDensity.adaptivePlatformDensity,
       shapeScheme = shapeScheme ?? defaultShapeScheme;

  /// The light theme.
  factory LacquerThemeData.light({RawDensity? density}) =>
      LacquerThemeData(colors: LacquerColors.light, density: density);

  /// The dark theme.
  factory LacquerThemeData.dark({RawDensity? density}) =>
      LacquerThemeData(colors: LacquerColors.dark, density: density);

  /// The theme for [brightness].
  factory LacquerThemeData.of(Brightness brightness, {RawDensity? density}) =>
      brightness == Brightness.dark
      ? LacquerThemeData.dark(density: density)
      : LacquerThemeData.light(density: density);

  /// Art Deco's own colours, for a list of palettes to choose from.
  ///
  /// In a palette of your own, the first colour is for the page, the second for
  /// metal and the third for what is selected.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'noire',
    label: 'Laque noire',
    swatches: [Color(0xFFEFE5D1), Color(0xFF866529), Color(0xFF982C1C)],
    darkSwatches: [Color(0xFF0C0B0A), Color(0xFFC9A35B), Color(0xFFB23A24)],
  );

  /// A theme in the colours of [palette]: the first is for the page, the second
  /// for metal and the third for what is selected, as in [LacquerColors.from].
  ///
  /// A colour that is missing is Art Deco's.
  ///
  /// ```dart
  /// const indigo = RawNamedPalette(
  ///   id: 'indigo',
  ///   label: 'Indigo',
  ///   swatches: [Color(0xFFE3E7EE), Color(0xFF7A6230), Color(0xFFA8283A)],
  ///   darkSwatches: [Color(0xFF0D1A3A), Color(0xFFCDAE6A), Color(0xFFC23A48)],
  /// );
  /// final theme = LacquerThemeData.fromPalette(indigo, Brightness.dark);
  /// ```
  factory LacquerThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness, {
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    LacquerOrnament ornament = LacquerOrnament.full,
  }) {
    if (palette == defaultPalette) {
      return LacquerThemeData(
        colors: brightness == Brightness.dark
            ? LacquerColors.dark
            : LacquerColors.light,
        density: density,
        shapeScheme: shapeScheme,
        ornament: ornament,
      );
    }
    final inks = palette.swatchesFor(brightness);
    return LacquerThemeData(
      colors: LacquerColors.from(
        brightness: brightness,
        background: inks.isEmpty ? null : inks[0],
        metal: inks.length > 1 ? inks[1] : null,
        lacquer: inks.length > 2 ? inks[2] : null,
      ),
      density: density,
      shapeScheme: shapeScheme,
      ornament: ornament,
    );
  }

  /// A theme from your own colours and fonts.
  ///
  /// The colours are as in [LacquerColors.from], and the fonts as in
  /// [LacquerTextTheme.from]. What you leave out is Art Deco's.
  ///
  /// ```dart
  /// LacquerThemeData.from(brightness: Brightness.dark, metal: const Color(0xFFB0A080), text: const RawTypeface(family: 'Georgia'))
  /// ```
  factory LacquerThemeData.from({
    required Brightness brightness,
    Color? background,
    Color? metal,
    Color? lacquer,
    RawTypeface? text,
    RawTypeface? display,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    LacquerOrnament ornament = LacquerOrnament.full,
  }) {
    final colors = LacquerColors.from(
      brightness: brightness,
      background: background,
      metal: metal,
      lacquer: lacquer,
    );
    return LacquerThemeData(
      colors: colors,
      textTheme: text == null && display == null
          ? null
          : LacquerTextTheme.from(colors, text: text, display: display),
      density: density,
      shapeScheme: shapeScheme,
      ornament: ornament,
    );
  }

  /// The sizes of the corners: 1 and 2 for small components, 12 and 16 for the
  /// cut corners of cards, dialogs and sheets.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 1,
      small: 2,
      medium: 12,
      large: 16,
      extraLarge: 18,
    ),
    stroke: 1,
  );

  /// The range of values that each step is made for. Values outside it work
  /// too.
  static const RawShapeRanges shapeRanges = RawShapeRanges(
    styles: {RawCornerStyle.round},
    extraSmall: RawBand(0, 4),
    small: RawBand(0, 6),
    medium: RawBand(6, 14),
    large: RawBand(8, 18),
    extraLarge: RawBand(10, 22),
    stroke: RawBand(1, 1.5),
  );

  /// The colours.
  final LacquerColors colors;

  /// The text styles.
  final LacquerTextTheme textTheme;

  /// How compact the controls are.
  final RawDensity density;

  /// The sizes of the corners. A component's style can set its own.
  final RawShapeScheme shapeScheme;

  /// The style of `LacquerButton`.
  final LacquerStyle? buttonStyle;

  /// The style of `LacquerButton.primary`.
  final LacquerStyle? primaryButtonStyle;

  /// The style of `LacquerButton.text` and `LacquerLink`.
  final LacquerStyle? textButtonStyle;

  /// The style of `LacquerIconButton`.
  final LacquerStyle? iconButtonStyle;

  /// The style of `LacquerTextField` and the other fields to type in.
  final LacquerStyle? textFieldStyle;

  /// The style of `LacquerSelect` and `LacquerDateField`.
  final LacquerStyle? selectStyle;

  /// The style of `LacquerToggleGroup`, and of checkboxes, radio buttons and
  /// switches below their own. See [LacquerSwitch.style].
  final LacquerStyle? toggleStyle;

  /// The style of `LacquerChip`.
  final LacquerStyle? chipStyle;

  /// The style of [LacquerTag].
  final LacquerStyle? tagStyle;

  /// The style of [LacquerTabBar] and [LacquerSegmentedButton].
  final LacquerStyle? tabStyle;

  /// The style of `LacquerListTile`.
  final LacquerStyle? listTileStyle;

  /// The style of `LacquerCard`.
  final LacquerStyle? cardStyle;

  /// The style of `LacquerSectionHeader`.
  final LacquerStyle? sectionHeaderStyle;

  /// The style of `LacquerAppBar`.
  final LacquerStyle? appBarStyle;

  /// The style of `LacquerNavigationBar`, `LacquerNavigationRail` and
  /// `LacquerNavigationDrawer`.
  final LacquerStyle? navigationStyle;

  /// The style of dialogs, and of sheets below [sheetStyle].
  final LacquerStyle? dialogStyle;

  /// The style of toasts.
  final LacquerStyle? toastStyle;

  /// The style of [LacquerSlider] and the range slider.
  final LacquerStyle? sliderStyle;

  /// The style of [LacquerProgressBar].
  final LacquerStyle? progressStyle;

  /// The style of [LacquerCheckbox], over [toggleStyle].
  final LacquerStyle? checkboxStyle;

  /// The style of [LacquerRadio], over [toggleStyle].
  final LacquerStyle? radioStyle;

  /// The style of [LacquerSwitch], over [toggleStyle].
  final LacquerStyle? switchStyle;

  /// The style of every menu: [LacquerMenu], the menu bar, and the lists of
  /// selects and the command palette.
  final LacquerStyle? menuStyle;

  /// The style of [LacquerCommandPalette], over [menuStyle].
  final LacquerStyle? commandPaletteStyle;

  /// The style of [LacquerPopover].
  final LacquerStyle? popoverStyle;

  /// The style of [LacquerTooltip].
  final LacquerStyle? tooltipStyle;

  /// The style of [LacquerHoverCard].
  final LacquerStyle? hoverCardStyle;

  /// The style of [LacquerSheet], over [dialogStyle].
  final LacquerStyle? sheetStyle;

  /// The style of [LacquerPanel], which dialogs and sheets are made of.
  final LacquerStyle? panelStyle;

  /// The style of [LacquerBanner].
  final LacquerStyle? bannerStyle;

  /// The style of [LacquerStatusView].
  final LacquerStyle? statusViewStyle;

  /// The style of [LacquerTable].
  final LacquerStyle? tableStyle;

  /// The style of [LacquerDataTable], over [tableStyle].
  final LacquerStyle? dataTableStyle;

  /// The style of [LacquerCalendar].
  final LacquerStyle? calendarStyle;

  /// The style of [LacquerAvatar].
  final LacquerStyle? avatarStyle;

  /// The style of [LacquerBadge].
  final LacquerStyle? badgeStyle;

  /// The style of [LacquerDivider].
  final LacquerStyle? dividerStyle;

  /// The style of [LacquerDisclosure].
  final LacquerStyle? disclosureStyle;

  /// The style of [LacquerBreadcrumb].
  final LacquerStyle? breadcrumbStyle;

  /// The style of [LacquerPagination].
  final LacquerStyle? paginationStyle;

  /// The style of [LacquerTree].
  final LacquerStyle? treeStyle;

  /// The style of [LacquerTimeline].
  final LacquerStyle? timelineStyle;

  /// The style of `LacquerSwap`.
  final LacquerStyle? swapStyle;

  /// The style of `LacquerAnimatedRows`.
  final LacquerStyle? animatedRowsStyle;

  /// The style of `LacquerCounter`.
  final LacquerStyle? counterStyle;

  /// The style of `LacquerArrivingText`.
  final LacquerStyle? arrivingTextStyle;

  /// The style of `LacquerFollowEnd`.
  final LacquerStyle? followEndStyle;

  /// The style of `LacquerWorkMark`.
  final LacquerStyle? workMarkStyle;

  /// The style of `LacquerCodeBlock`.
  final LacquerStyle? codeBlockStyle;

  /// The style of `LacquerSoundBars`.
  final LacquerStyle? soundBarsStyle;

  /// The style of [LacquerSlideToConfirm] and [LacquerHoldToConfirm].
  final LacquerStyle? confirmStyle;

  /// The style of the list of [LacquerMentions], over [menuStyle].
  final LacquerStyle? mentionsStyle;

  /// The style of [showLacquerImageViewer].
  final LacquerStyle? imageViewerStyle;

  /// The style of the cards of a [LacquerBoard].
  final LacquerStyle? boardStyle;

  /// The style of every chart: [LacquerLineChart], [LacquerAreaChart],
  /// [LacquerBarChart] and [LacquerPieChart].
  final LacquerStyle? chartStyle;

  /// How much decoration it has. [LacquerOrnament.quiet] and
  /// [LacquerOrnament.plain] have less than [LacquerOrnament.full], the
  /// default.
  final LacquerOrnament ornament;

  /// The sizes of the controls; [LacquerMetrics.standard] by default.
  final LacquerMetrics metrics;

  /// The animations; [LacquerMotion.standard] by default, and none with
  /// [LacquerMotion.off].
  final LacquerMotion motion;

  /// The icons of the components, such as the one for closing. They are
  /// Lucide's ([lucide]) unless you replace some with `glyphs.merge`.
  ///
  /// ```dart
  /// LacquerThemeData.dark().copyWith(glyphs: LacquerThemeData.lucide.merge(RawGlyphs.icons({RawGlyph.close: myClose})))
  /// ```
  final RawGlyphs glyphs;

  /// Your app's own theme values, read with [extension].
  final RawThemeExtensions extensions;

  /// Whether components fit themselves to the card or the list they are in. A
  /// [LacquerMergeScope] overrides it. See [LacquerMerge].
  ///
  /// ```dart
  /// LacquerThemeData.light().copyWith(
  ///   merges: const LacquerMerges(byKind: {LacquerButton: LacquerMerge.separate}),
  /// )
  /// ```
  final LacquerMerges merges;

  /// Your own value of type [T] in [extensions], or null.
  T? extension<T>() => extensions.get<T>();

  /// The icons of Lucide, by their role.
  static const RawGlyphs lucide = RawGlyphs.icons({
    RawGlyph.back: LucideIcons.arrowLeft,
    RawGlyph.forward: LucideIcons.arrowRight,
    RawGlyph.close: LucideIcons.x,
    RawGlyph.menu: LucideIcons.menu,
    RawGlyph.more: LucideIcons.ellipsis,
    RawGlyph.expand: LucideIcons.chevronDown,
    RawGlyph.collapse: LucideIcons.chevronUp,
    RawGlyph.dropdown: LucideIcons.chevronDown,
    RawGlyph.chevronStart: LucideIcons.chevronLeft,
    RawGlyph.chevronEnd: LucideIcons.chevronRight,
    RawGlyph.check: LucideIcons.check,
    RawGlyph.indeterminate: LucideIcons.minus,
    RawGlyph.search: LucideIcons.search,
    RawGlyph.clear: LucideIcons.x,
    RawGlyph.calendar: LucideIcons.calendar,
    RawGlyph.clock: LucideIcons.clock,
    RawGlyph.reveal: LucideIcons.eye,
    RawGlyph.conceal: LucideIcons.eyeOff,
    RawGlyph.sortAscending: LucideIcons.arrowUp,
    RawGlyph.sortDescending: LucideIcons.arrowDown,
    RawGlyph.sortable: LucideIcons.arrowUpDown,
    RawGlyph.dragHandle: LucideIcons.gripVertical,
    RawGlyph.add: LucideIcons.plus,
    RawGlyph.remove: LucideIcons.minus,
    RawGlyph.upload: LucideIcons.upload,
    RawGlyph.busy: LucideIcons.loader,
    RawGlyph.info: LucideIcons.info,
    RawGlyph.success: LucideIcons.circleCheck,
    RawGlyph.warning: LucideIcons.triangleAlert,
    RawGlyph.error: LucideIcons.circleAlert,
    LacquerGlyph.invalid: LucideIcons.triangleAlert,
    LacquerGlyph.empty: LucideIcons.inbox,
    LacquerGlyph.image: LucideIcons.image,
    LacquerGlyph.dateRange: LucideIcons.calendarRange,
    LacquerGlyph.browse: LucideIcons.folderOpen,
    LacquerGlyph.file: LucideIcons.file,
    LacquerGlyph.pull: LucideIcons.arrowDown,
  });

  /// The frame of [ornament].
  LacquerFrame get frame => ornament.frame;

  /// The trim of [ornament].
  LacquerTrim get trim => ornament.trim;

  /// The width of thin lines.
  double get stroke => shapeScheme.stroke ?? 1;

  /// A copy with the given values replaced.
  ///
  /// New [colors] without a [textTheme] also change the colours of the text.
  LacquerThemeData copyWith({
    LacquerColors? colors,
    LacquerTextTheme? textTheme,
    RawDensity? density,
    RawShapeScheme? shapeScheme,
    LacquerStyle? buttonStyle,
    LacquerStyle? primaryButtonStyle,
    LacquerStyle? textButtonStyle,
    LacquerStyle? iconButtonStyle,
    LacquerStyle? textFieldStyle,
    LacquerStyle? selectStyle,
    LacquerStyle? toggleStyle,
    LacquerStyle? chipStyle,
    LacquerStyle? tagStyle,
    LacquerStyle? tabStyle,
    LacquerStyle? listTileStyle,
    LacquerStyle? cardStyle,
    LacquerStyle? sectionHeaderStyle,
    LacquerStyle? appBarStyle,
    LacquerStyle? navigationStyle,
    LacquerStyle? dialogStyle,
    LacquerStyle? toastStyle,
    LacquerStyle? sliderStyle,
    LacquerStyle? progressStyle,
    LacquerStyle? checkboxStyle,
    LacquerStyle? radioStyle,
    LacquerStyle? switchStyle,
    LacquerStyle? menuStyle,
    LacquerStyle? commandPaletteStyle,
    LacquerStyle? popoverStyle,
    LacquerStyle? tooltipStyle,
    LacquerStyle? hoverCardStyle,
    LacquerStyle? sheetStyle,
    LacquerStyle? panelStyle,
    LacquerStyle? bannerStyle,
    LacquerStyle? statusViewStyle,
    LacquerStyle? tableStyle,
    LacquerStyle? dataTableStyle,
    LacquerStyle? calendarStyle,
    LacquerStyle? avatarStyle,
    LacquerStyle? badgeStyle,
    LacquerStyle? dividerStyle,
    LacquerStyle? disclosureStyle,
    LacquerStyle? breadcrumbStyle,
    LacquerStyle? paginationStyle,
    LacquerStyle? treeStyle,
    LacquerStyle? timelineStyle,
    LacquerStyle? swapStyle,
    LacquerStyle? animatedRowsStyle,
    LacquerStyle? counterStyle,
    LacquerStyle? arrivingTextStyle,
    LacquerStyle? followEndStyle,
    LacquerStyle? workMarkStyle,
    LacquerStyle? codeBlockStyle,
    LacquerStyle? soundBarsStyle,
    LacquerStyle? confirmStyle,
    LacquerStyle? mentionsStyle,
    LacquerStyle? imageViewerStyle,
    LacquerStyle? boardStyle,
    LacquerStyle? chartStyle,
    LacquerOrnament? ornament,
    LacquerMetrics? metrics,
    LacquerMotion? motion,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    LacquerMerges? merges,
  }) => LacquerThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : this.textTheme._recoloured(this.colors, colors)),
    density: density ?? this.density,
    shapeScheme: shapeScheme ?? this.shapeScheme,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    toggleStyle: toggleStyle ?? this.toggleStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    tabStyle: tabStyle ?? this.tabStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    hoverCardStyle: hoverCardStyle ?? this.hoverCardStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    panelStyle: panelStyle ?? this.panelStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    mentionsStyle: mentionsStyle ?? this.mentionsStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    ornament: ornament ?? this.ornament,
    metrics: metrics ?? this.metrics,
    motion: motion ?? this.motion,
    glyphs: glyphs ?? this.glyphs,
    extensions: extensions ?? this.extensions,
    merges: merges ?? this.merges,
  );

  List<Object?> get _styles => [
    buttonStyle,
    primaryButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    textFieldStyle,
    selectStyle,
    toggleStyle,
    chipStyle,
    tagStyle,
    tabStyle,
    listTileStyle,
    cardStyle,
    sectionHeaderStyle,
    appBarStyle,
    navigationStyle,
    dialogStyle,
    toastStyle,
    sliderStyle,
    progressStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    menuStyle,
    commandPaletteStyle,
    popoverStyle,
    tooltipStyle,
    hoverCardStyle,
    sheetStyle,
    panelStyle,
    bannerStyle,
    statusViewStyle,
    tableStyle,
    dataTableStyle,
    calendarStyle,
    avatarStyle,
    badgeStyle,
    dividerStyle,
    disclosureStyle,
    breadcrumbStyle,
    paginationStyle,
    treeStyle,
    timelineStyle,
    swapStyle,
    animatedRowsStyle,
    counterStyle,
    arrivingTextStyle,
    followEndStyle,
    workMarkStyle,
    codeBlockStyle,
    soundBarsStyle,
    confirmStyle,
    mentionsStyle,
    imageViewerStyle,
    boardStyle,
    chartStyle,
  ];

  /// Between [a] and [b], to animate a change of theme.
  static LacquerThemeData lerp(
    LacquerThemeData a,
    LacquerThemeData b,
    double t,
  ) {
    if (t <= 0) return a;
    if (t >= 1) return b;
    final s = t < 0.5 ? a : b;
    return LacquerThemeData(
      colors: LacquerColors.lerp(a.colors, b.colors, t),
      textTheme: LacquerTextTheme.lerp(a.textTheme, b.textTheme, t),
      density: s.density,
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      buttonStyle: s.buttonStyle,
      primaryButtonStyle: s.primaryButtonStyle,
      textButtonStyle: s.textButtonStyle,
      iconButtonStyle: s.iconButtonStyle,
      textFieldStyle: s.textFieldStyle,
      selectStyle: s.selectStyle,
      toggleStyle: s.toggleStyle,
      chipStyle: s.chipStyle,
      tagStyle: s.tagStyle,
      tabStyle: s.tabStyle,
      listTileStyle: s.listTileStyle,
      cardStyle: s.cardStyle,
      sectionHeaderStyle: s.sectionHeaderStyle,
      appBarStyle: s.appBarStyle,
      navigationStyle: s.navigationStyle,
      dialogStyle: s.dialogStyle,
      toastStyle: s.toastStyle,
      sliderStyle: s.sliderStyle,
      progressStyle: s.progressStyle,
      checkboxStyle: s.checkboxStyle,
      radioStyle: s.radioStyle,
      switchStyle: s.switchStyle,
      menuStyle: s.menuStyle,
      commandPaletteStyle: s.commandPaletteStyle,
      popoverStyle: s.popoverStyle,
      tooltipStyle: s.tooltipStyle,
      hoverCardStyle: s.hoverCardStyle,
      sheetStyle: s.sheetStyle,
      panelStyle: s.panelStyle,
      bannerStyle: s.bannerStyle,
      statusViewStyle: s.statusViewStyle,
      tableStyle: s.tableStyle,
      dataTableStyle: s.dataTableStyle,
      calendarStyle: s.calendarStyle,
      avatarStyle: s.avatarStyle,
      badgeStyle: s.badgeStyle,
      dividerStyle: s.dividerStyle,
      disclosureStyle: s.disclosureStyle,
      breadcrumbStyle: s.breadcrumbStyle,
      paginationStyle: s.paginationStyle,
      treeStyle: s.treeStyle,
      timelineStyle: s.timelineStyle,
      swapStyle: s.swapStyle,
      animatedRowsStyle: s.animatedRowsStyle,
      counterStyle: s.counterStyle,
      arrivingTextStyle: s.arrivingTextStyle,
      followEndStyle: s.followEndStyle,
      workMarkStyle: s.workMarkStyle,
      codeBlockStyle: s.codeBlockStyle,
      soundBarsStyle: s.soundBarsStyle,
      confirmStyle: s.confirmStyle,
      mentionsStyle: s.mentionsStyle,
      imageViewerStyle: s.imageViewerStyle,
      boardStyle: s.boardStyle,
      chartStyle: s.chartStyle,
      ornament: LacquerOrnament.lerp(a.ornament, b.ornament, t),
      metrics: LacquerMetrics.lerp(a.metrics, b.metrics, t),
      motion: LacquerMotion.lerp(a.motion, b.motion, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      merges: s.merges,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is LacquerThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.density == density &&
      other.shapeScheme == shapeScheme &&
      other.ornament == ornament &&
      other.metrics == metrics &&
      other.motion == motion &&
      other.glyphs == glyphs &&
      other.extensions == extensions &&
      other.merges == merges &&
      listEquals(other._styles, _styles);

  @override
  int get hashCode => Object.hash(
    colors,
    textTheme,
    density,
    shapeScheme,
    ornament,
    metrics,
    motion,
    glyphs,
    extensions,
    merges,
    Object.hashAll(_styles),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<LacquerColors>('colors', colors))
      ..add(DiagnosticsProperty<LacquerTextTheme>('textTheme', textTheme))
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme))
      ..add(DiagnosticsProperty<LacquerOrnament>('ornament', ornament))
      ..add(
        DiagnosticsProperty<LacquerMetrics>(
          'metrics',
          metrics,
          defaultValue: LacquerMetrics.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerMotion>(
          'motion',
          motion,
          defaultValue: LacquerMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawGlyphs>('glyphs', glyphs, defaultValue: lucide),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      )
      ..add(
        DiagnosticsProperty<LacquerMerges>(
          'merges',
          merges,
          defaultValue: const LacquerMerges(),
        ),
      );
  }
}

/// The icons that Art Deco adds to ui_core's [RawGlyph].
/// [LacquerThemeData.glyphs] draws them all.
///
/// ```dart
/// LacquerThemeData.dark().copyWith(glyphs: LacquerThemeData.lucide.merge(RawGlyphs({LacquerGlyph.empty: (context) => const Text('∅')})))
/// ```
abstract final class LacquerGlyph {
  /// Beside the error of a field.
  static const RawGlyph invalid = RawGlyph('lacquer.invalid');

  /// In an empty status view.
  static const RawGlyph empty = RawGlyph('lacquer.empty');

  /// In place of a picture that isn't there.
  static const RawGlyph image = RawGlyph('lacquer.image');

  /// The icon of a date range field.
  static const RawGlyph dateRange = RawGlyph('lacquer.dateRange');

  /// On the button that chooses a file.
  static const RawGlyph browse = RawGlyph('lacquer.browse');

  /// Beside a chosen file.
  static const RawGlyph file = RawGlyph('lacquer.file');

  /// The arrow of a pull to refresh.
  static const RawGlyph pull = RawGlyph('lacquer.pull');
}

/// The theme's icon for [glyph], with the size and colour of the `IconTheme`
/// unless [size] and [color] are given.
///
/// ```dart
/// lacquerGlyph(context, RawGlyph.close, size: 18)
/// ```
Widget lacquerGlyph(
  BuildContext context,
  RawGlyph glyph, {
  double? size,
  Color? color,
}) {
  final drawn = Builder(
    builder: (context) => LacquerTheme.of(context).glyphs.build(context, glyph),
  );
  return size == null && color == null
      ? drawn
      : IconTheme.merge(
          data: IconThemeData(size: size, color: color),
          child: drawn,
        );
}

/// Gives Art Deco's theme to [child], with its text, icons, selection colours,
/// spacing and the smallest area to press. Put it once in an app's `builder:`.
///
/// ```dart
/// LacquerTheme(data: LacquerThemeData.dark(), child: page)
/// ```
class LacquerTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const LacquerTheme({super.key, required this.data, required this.child});

  /// The theme.
  final LacquerThemeData data;

  /// The widget that gets the theme.
  final Widget child;

  /// The least area that can be pressed: 40 by 40 for touch, 24 by 24 for a
  /// mouse.
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final LacquerThemeData _fallback = LacquerThemeData.dark();

  /// The theme above [context]; the dark one when there is none.
  ///
  /// For right-to-left text it has [LacquerTextTheme.untracked].
  static LacquerThemeData of(BuildContext context) =>
      maybeOf(context) ?? _directed(context, _fallback);

  /// The theme above [context], or null.
  static LacquerThemeData? maybeOf(BuildContext context) {
    final data = context
        .dependOnInheritedWidgetOfExactType<_InheritedLacquerTheme>()
        ?.theme
        .data;
    return data == null ? null : _directed(context, _inlaid(data));
  }

  static final Expando<LacquerThemeData> _untracked = Expando();
  static final Expando<LacquerThemeData> _inlays = Expando();

  // [data] with its ornament's inlay as its metal: the given metal for
  // brass, the inlay's tone otherwise, as LacquerColors.from(metal:) takes
  // one: the inlaid lines, the metal as words and marks, and the words on a
  // metal fill one of the look's own.
  static LacquerThemeData _inlaid(LacquerThemeData data) {
    final c = data.colors;
    final tone = data.ornament.inlay.toneFor(c.brightness);
    if (tone == null) return data;
    return _inlays[data] ??= data.copyWith(
      colors: c.copyWith(
        metal: tone,
        accent: tone,
        onMetal: RawPalette.mostReadable(
          [
            c.onMetal,
            c.brightness == Brightness.dark
                ? LacquerColors.light.onMetal
                : LacquerColors.dark.onMetal,
          ],
          on: [tone],
        ),
      ),
    );
  }

  // [data] as the words read in [context]: right to left, untracked.
  static LacquerThemeData _directed(
    BuildContext context,
    LacquerThemeData data,
  ) => Directionality.maybeOf(context) == TextDirection.rtl
      ? _untracked[data] ??= data.copyWith(textTheme: data.textTheme.untracked)
      : data;

  @override
  Widget build(BuildContext context) {
    final colors = _inlaid(data).colors;
    Widget under = _InheritedLacquerTheme(
      theme: this,
      child: RawSpacingScope(
        spacing: RawSpacing.fallback,
        child: RawTapTargetScope(
          targets: tapTargets,
          child: DefaultSelectionStyle(
            cursorColor: colors.metal,
            selectionColor: colors.metal.withValues(alpha: 0.32),
            child: IconTheme(
              data: IconThemeData(color: colors.text, size: 20),
              child: DefaultTextStyle(
                style: data.textTheme.body,
                child: RawTypefaceScope.merge(
                  typefaces: [
                    data.textTheme.typeface,
                    data.textTheme.displayTypeface,
                  ],
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return under;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LacquerThemeData>('data', data));
  }
}

class _InheritedLacquerTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _InheritedLacquerTheme({required this.theme, required super.child});

  final LacquerTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      LacquerTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_InheritedLacquerTheme old) =>
      theme.data != old.theme.data;
}

/// A [LacquerTheme] that animates a change of its theme, such as from light to
/// dark. With Reduce Motion on it changes at once.
///
/// ```dart
/// AnimatedLacquerTheme(data: LacquerThemeData.fromPalette(palette, Brightness.dark), child: page)
/// ```
class AnimatedLacquerTheme extends StatefulWidget {
  /// Gives [data] to [child], and animates every change of it.
  const AnimatedLacquerTheme({
    super.key,
    required this.data,
    required this.child,
  });

  /// The theme.
  final LacquerThemeData data;

  /// The widget that gets the theme.
  final Widget child;

  @override
  State<AnimatedLacquerTheme> createState() => _AnimatedLacquerThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<LacquerThemeData>('data', data));
  }
}

class _AnimatedLacquerThemeState extends State<AnimatedLacquerTheme>
    with SingleTickerProviderStateMixin {
  late final AnimationController _t = AnimationController(vsync: this)
    ..value = 1;
  late LacquerThemeData _from = widget.data;
  late LacquerThemeData _to = widget.data;

  @override
  void didUpdateWidget(AnimatedLacquerTheme old) {
    super.didUpdateWidget(old);
    if (widget.data == _to) return;
    _from = LacquerThemeData.lerp(_from, _to, _t.value);
    _to = widget.data;
    if (rawReduceMotionOf(context)) {
      _t.value = 1;
      return;
    }
    _t
      ..value = 0
      ..springTo(
        1,
        rawSpring(
          dampingRatio: _to.motion.themeSpring.dampingRatio,
          stiffness: _to.motion.themeSpring.stiffness,
        ),
      );
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _t,
    builder: (context, child) => LacquerTheme(
      data: _t.value >= 1 ? _to : LacquerThemeData.lerp(_from, _to, _t.value),
      child: child!,
    ),
    child: widget.child,
  );
}

/// Reads the theme as `context.lacquerTheme`.
extension LacquerThemeContext on BuildContext {
  /// The nearest theme, as in `context.lacquerTheme.colors.text`.
  LacquerThemeData get lacquerTheme => LacquerTheme.of(this);
}
