import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../parts/action_button.dart';
import '../parts/action_group.dart';
import '../parts/button.dart';
import '../parts/choices.dart';
import '../parts/progress.dart';
import '../parts/text_field.dart';
import 'colors.dart';
import 'palette.dart';
import 'scale.dart';
import 'shape.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// Spectrum's theme: its colours, its type, its corners, how large it is drawn,
/// and one look for each kind of part.
///
/// ```dart
/// SpectrumApp(
///   theme: SpectrumThemeData.light(
///     accent: SpectrumHue.indigo,
///     // Buttons as square as the tools, and nothing else.
///     corners: const SpectrumCorners(button: 8),
///   ),
///   home: const Files(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class SpectrumThemeData with Diagnosticable {
  /// Every value given.
  SpectrumThemeData({
    required this.colors,
    required this.textTheme,
    this.corners = const SpectrumCorners(),
    this.scale,
    RawGlyphs? glyphs,
    this.buttonStyle,
    this.actionButtonStyle,
    this.toggleButtonStyle,
    this.progressStyle,
    this.textFieldStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
  }) : glyphs = glyphs ?? spectrumGlyphs;

  /// The light look. [accent] is one of Spectrum's hues, or
  /// [accentColor] an app's own colour; [typeface] the app's own in place of
  /// the bundled one. [scale] is a pointer's or a finger's size for every
  /// device; the device's own when null.
  factory SpectrumThemeData.light({
    SpectrumHue? accent,
    Color? accentColor,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    SpectrumCorners corners = const SpectrumCorners(),
    SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
  }) {
    assert(
      accent == null || accentColor == null,
      'Give a hue or a colour, not both.',
    );
    final own = SpectrumColors.light;
    final colors = accentColor != null
        ? own.withAccent(SpectrumRamp.from(accentColor))
        : accent != null
        ? own.withAccent(own.palette[accent])
        : own;
    return SpectrumThemeData(
      colors: colors,
      textTheme: SpectrumTextTheme.from(
        colors,
        typeface: typeface ?? SpectrumTextTheme.frameSans,
        codeTypeface: codeTypeface ?? SpectrumTextTheme.frameCode,
        scale: scale ?? SpectrumScale.medium,
      ),
      corners: corners,
      scale: scale,
      glyphs: glyphs,
      buttonStyle: buttonStyle,
      actionButtonStyle: actionButtonStyle,
      toggleButtonStyle: toggleButtonStyle,
      progressStyle: progressStyle,
      textFieldStyle: textFieldStyle,
      checkboxStyle: checkboxStyle,
      radioStyle: radioStyle,
      switchStyle: switchStyle,
    );
  }

  /// The dark look, with the same values to give as [SpectrumThemeData.light].
  factory SpectrumThemeData.dark({
    SpectrumHue? accent,
    Color? accentColor,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    SpectrumCorners corners = const SpectrumCorners(),
    SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
  }) {
    assert(
      accent == null || accentColor == null,
      'Give a hue or a colour, not both.',
    );
    final own = SpectrumColors.dark;
    final colors = accentColor != null
        ? own.withAccent(SpectrumRamp.from(accentColor, dark: true))
        : accent != null
        ? own.withAccent(own.palette[accent])
        : own;
    return SpectrumThemeData(
      colors: colors,
      textTheme: SpectrumTextTheme.from(
        colors,
        typeface: typeface ?? SpectrumTextTheme.frameSans,
        codeTypeface: codeTypeface ?? SpectrumTextTheme.frameCode,
        scale: scale ?? SpectrumScale.medium,
      ),
      corners: corners,
      scale: scale,
      glyphs: glyphs,
      buttonStyle: buttonStyle,
      actionButtonStyle: actionButtonStyle,
      toggleButtonStyle: toggleButtonStyle,
      progressStyle: progressStyle,
      textFieldStyle: textFieldStyle,
      checkboxStyle: checkboxStyle,
      radioStyle: radioStyle,
      switchStyle: switchStyle,
    );
  }

  /// The colours.
  final SpectrumColors colors;

  /// The type.
  final SpectrumTextTheme textTheme;

  /// The corners of the parts.
  final SpectrumCorners corners;

  /// How large everything is drawn; [SpectrumScale.of] the device when null.
  final SpectrumScale? scale;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [SpectrumButton]'s look.
  final SpectrumStyle? buttonStyle;

  /// Every [SpectrumActionButton]'s and [SpectrumCloseButton]'s look.
  final SpectrumStyle? actionButtonStyle;

  /// Every [SpectrumToggleButton]'s and [SpectrumToggleButtonGroup]'s look.
  final SpectrumStyle? toggleButtonStyle;

  /// Every [SpectrumProgressBar]'s and [SpectrumProgressCircle]'s look.
  final SpectrumStyle? progressStyle;

  /// Every [SpectrumTextField]'s and [SpectrumSearchField]'s look.
  final SpectrumStyle? textFieldStyle;

  /// Every [SpectrumCheckbox]'s look.
  final SpectrumStyle? checkboxStyle;

  /// Every [SpectrumRadio]'s look.
  final SpectrumStyle? radioStyle;

  /// Every [SpectrumSwitch]'s look.
  final SpectrumStyle? switchStyle;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// A copy with the values given changed.
  SpectrumThemeData copyWith({
    SpectrumColors? colors,
    SpectrumTextTheme? textTheme,
    SpectrumCorners? corners,
    SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
  }) => SpectrumThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? this.textTheme,
    corners: corners ?? this.corners,
    scale: scale ?? this.scale,
    glyphs: glyphs ?? this.glyphs,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    actionButtonStyle: actionButtonStyle ?? this.actionButtonStyle,
    toggleButtonStyle: toggleButtonStyle ?? this.toggleButtonStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
  );

  /// Between [a] and [b], for a change of theme that takes a while.
  static SpectrumThemeData lerp(
    SpectrumThemeData a,
    SpectrumThemeData b,
    double t,
  ) => identical(a, b)
      ? a
      : (t < 0.5 ? a : b).copyWith(
          colors: SpectrumColors.lerp(a.colors, b.colors, t),
          textTheme: SpectrumTextTheme.lerp(a.textTheme, b.textTheme, t),
          corners: SpectrumCorners.lerp(a.corners, b.corners, t),
        );

  List<Object?> get _all => [
    colors,
    textTheme,
    corners,
    scale,
    glyphs,
    buttonStyle,
    actionButtonStyle,
    toggleButtonStyle,
    progressStyle,
    textFieldStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<SpectrumColors>('colors', colors))
      ..add(DiagnosticsProperty<SpectrumCorners>('corners', corners))
      ..add(EnumProperty<SpectrumScale>('scale', scale, defaultValue: null));
  }
}

/// Gives a subtree Spectrum's theme.
///
/// {@category Theme}
class SpectrumTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const SpectrumTheme({super.key, required this.data, required this.child});

  /// The theme.
  final SpectrumThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of Spectrum's parts: 40 by 40 for a finger, as large as
  /// its buttons are drawn, and 24 by 24 for a pointer. A part drawn smaller
  /// takes a tap over that much round it. [SpectrumTheme] declares them unless
  /// a `RawTapTargetScope` over it declares the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: SpectrumApp(...))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final SpectrumThemeData _fallback = SpectrumThemeData.light();

  /// The theme above [context], or the light one when there is none.
  static SpectrumThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static SpectrumThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SpectrumScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final sized = spectrumAt(
      this.data,
      this.data.scale ?? SpectrumScale.of(context),
    );
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? spectrumStrong(sized)
        : sized;
    final themed = _SpectrumScope(
      given: this.data,
      data: data,
      child: SpectrumDefaults(data: data, child: child),
    );
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SpectrumThemeData>('data', data));
  }
}

/// The words, icons and marks of [data] for what names no style of its own. Not
/// exported.
class SpectrumDefaults extends StatelessWidget {
  /// Sets them for [child].
  const SpectrumDefaults({super.key, required this.data, required this.child});

  /// The theme.
  final SpectrumThemeData data;

  /// What takes them.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    return IconTheme(
      data: IconThemeData(
        color: colors.body,
        size: 20 * data.textTheme.scale.factor,
        applyTextScaling: true,
      ),
      child: DefaultSelectionStyle(
        cursorColor: colors.body,
        selectionColor: colors.accent[selectionStep(colors)],
        child: DefaultTextStyle(
          style: data.textTheme.ui.m,
          child: RawTypefaceScope.merge(
            typefaces: [data.textTheme.typeface, data.textTheme.codeTypeface],
            child: child,
          ),
        ),
      ),
    );
  }

  /// The step of the accent behind chosen words.
  static int selectionStep(SpectrumColors colors) => colors.isDark ? 500 : 300;
}

class _SpectrumScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _SpectrumScope({
    required this.given,
    required this.data,
    required super.child,
  });

  // As the app gave it.
  final SpectrumThemeData given;

  // At its scale, or its stronger form.
  final SpectrumThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SpectrumTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_SpectrumScope old) =>
      !identical(data, old.data) && data != old.data;
}
