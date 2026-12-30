import 'dart:ui' show Brightness, Color;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show ColorProperty;

import 'oklch.dart';

/// Hologram's colours: one accent colour of light on a quiet background, almost
/// black in dark mode and pale in light mode.
///
/// Green stands for success, amber for a warning and red for danger; one that
/// is close to the accent colour moves away from it.
///
/// [HologramColors.dark] and [HologramColors.light] make all colours from a hue
/// and a chroma, and [copyWith] replaces single ones. [lightModeStyle] chooses
/// how filled surfaces look in light mode.
///
/// ```dart
/// HologramThemeData.dark(colors: HologramColors.dark(hue: 293, chroma: .14))
/// ```
///
/// {@category Theme}
@immutable
class HologramColors with Diagnosticable {
  /// The colours, each given.
  const HologramColors({
    required this.brightness,
    required this.room,
    required this.panel,
    required this.light,
    required this.core,
    required this.ink,
    required this.inkMuted,
    required this.inkFaint,
    required this.onSolid,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.infoCore,
    required this.successCore,
    required this.warningCore,
    required this.dangerCore,
    HologramLightModeStyle? lightModeStyle,
    @Deprecated(
      'Use lightModeStyle. This was deprecated after hologram_ui 5.1.3.',
    )
    HologramLightModeStyle? dayStyle,
  }) : lightModeStyle = lightModeStyle ?? dayStyle ?? defaultLightModeStyle;

  /// The colours in dark mode, for a [hue] in OKLCH degrees and a [chroma].
  /// [lightness] is that of the accent colour; null uses 0.84, or down to 0.76
  /// for blues and violets, which would lose their colour otherwise.
  factory HologramColors.dark({
    double hue = defaultHue,
    double chroma = defaultChroma,
    double? lightness,
  }) {
    final h = hue;
    final lightL = lightness ?? hologramDarkLightness(hue, chroma);
    final s = _statusHues(h);
    return HologramColors(
      brightness: Brightness.dark,
      room: hologramOklch(0.135, 0.014, h),
      panel: hologramOklch(0.135, 0.014, h),
      light: hologramOklch(lightL, chroma, h),
      core: hologramOklch(0.97, _min(chroma * 0.3, 0.03), h),
      ink: hologramOklch(0.975, 0.012, h),
      inkMuted: hologramOklch(0.80, 0.03, h),
      inkFaint: hologramOklch(0.67, 0.022, h),
      onSolid: hologramOklch(0.975, 0.012, h),
      info: s.info == h
          ? hologramOklch(lightL, chroma, h)
          : hologramOklch(
              hologramDarkLightness(s.info, chroma),
              chroma,
              s.info,
            ),
      success: hologramOklch(0.83, 0.15, s.success),
      warning: hologramOklch(0.86, 0.135, s.warning),
      danger: hologramOklch(0.74, 0.16, s.danger),
      infoCore: hologramOklch(0.97, 0.03, s.info),
      successCore: hologramOklch(0.97, 0.03, s.success),
      warningCore: hologramOklch(0.97, 0.03, s.warning),
      dangerCore: hologramOklch(0.97, 0.03, s.danger),
    );
  }

  /// The colours in light mode, for a [hue] in OKLCH degrees and a [chroma].
  ///
  /// With [HologramLightModeStyle.ink] as the [style], filled surfaces have a
  /// dark colour with white text, and [core] and the other core colours are
  /// pale tints.
  factory HologramColors.light({
    double hue = defaultHue,
    double chroma = defaultChroma,
    HologramLightModeStyle style = defaultLightModeStyle,
  }) {
    final h = hue;
    final s = _statusHues(h);
    final inkC = _min(chroma + 0.02, 0.15);
    if (style == HologramLightModeStyle.ink) {
      final film = chroma * 0.75 < 0.02 ? 0.02 : chroma * 0.75;
      return HologramColors(
        brightness: Brightness.light,
        lightModeStyle: style,
        room: hologramOklch(0.925, 0.013, h),
        panel: hologramOklch(0.965, 0.010, h),
        light: hologramOklch(0.47, inkC, h),
        core: hologramOklch(0.84, film, h),
        ink: hologramOklch(0.23, 0.03, h),
        inkMuted: hologramOklch(0.43, 0.035, h),
        inkFaint: hologramOklch(0.50, 0.025, h),
        onSolid: hologramOklch(0.985, 0.01, h),
        info: hologramOklch(0.45, inkC, s.info),
        success: hologramOklch(0.45, 0.12, s.success),
        warning: hologramOklch(0.47, 0.11, s.warning - 14),
        danger: hologramOklch(0.48, 0.17, s.danger),
        infoCore: hologramOklch(0.84, film, s.info),
        successCore: hologramOklch(0.86, 0.08, s.success),
        warningCore: hologramOklch(0.88, 0.08, s.warning),
        dangerCore: hologramOklch(0.86, 0.07, s.danger),
      );
    }
    final vivid = _min(chroma + 0.015, 0.13);
    return HologramColors(
      brightness: Brightness.light,
      room: hologramOklch(0.925, 0.013, h),
      panel: hologramOklch(0.965, 0.010, h),
      light: hologramOklch(0.47, inkC, h),
      core: hologramOklch(0.84, vivid, h),
      ink: hologramOklch(0.23, 0.03, h),
      inkMuted: hologramOklch(0.43, 0.035, h),
      inkFaint: hologramOklch(0.50, 0.025, h),
      onSolid: hologramOklch(0.23, 0.03, h),
      info: hologramOklch(0.45, inkC, s.info),
      success: hologramOklch(0.45, 0.12, s.success),
      warning: hologramOklch(0.47, 0.11, s.warning - 14),
      danger: hologramOklch(0.48, 0.17, s.danger),
      infoCore: hologramOklch(0.84, vivid, s.info),
      successCore: hologramOklch(0.84, 0.13, s.success),
      warningCore: hologramOklch(0.87, 0.12, s.warning),
      dangerCore: hologramOklch(0.80, 0.11, s.danger),
    );
  }

  /// The old name of [HologramColors.dark].
  @Deprecated(
    'Use HologramColors.dark. This was deprecated after hologram_ui 5.1.3.',
  )
  factory HologramColors.night({double hue, double chroma, double? lightness}) =
      HologramColors.dark;

  /// The old name of [HologramColors.light].
  @Deprecated(
    'Use HologramColors.light. This was deprecated after hologram_ui 5.1.3.',
  )
  factory HologramColors.day({
    double hue,
    double chroma,
    HologramLightModeStyle style,
  }) = HologramColors.light;

  /// The hue of Hologram: cyan, 212° in OKLCH.
  static const double defaultHue = 212;

  /// The chroma of Hologram.
  static const double defaultChroma = 0.115;

  /// How Hologram fills surfaces in light mode.
  static const HologramLightModeStyle defaultLightModeStyle =
      HologramLightModeStyle.vivid;

  /// The old name of [defaultLightModeStyle].
  @Deprecated(
    'Use defaultLightModeStyle. This was deprecated after hologram_ui 5.1.3.',
  )
  static const HologramLightModeStyle defaultDayStyle = defaultLightModeStyle;

  /// How filled surfaces look in light mode. Dark mode doesn't use it.
  final HologramLightModeStyle lightModeStyle;

  /// The old name of [lightModeStyle].
  @Deprecated(
    'Use lightModeStyle. This was deprecated after hologram_ui 5.1.3.',
  )
  HologramLightModeStyle get dayStyle => lightModeStyle;

  /// Light or dark.
  final Brightness brightness;

  /// The background of all pages.
  final Color room;

  /// The background behind a menu, a dialog or a sheet, so that the page
  /// doesn't shine through.
  final Color panel;

  /// The accent colour. In dark mode surfaces, borders and glows have it, and
  /// in light mode the lines and text in the accent colour.
  final Color light;

  /// In dark mode the brightest colour, almost white. In light mode the colour
  /// of filled surfaces, as the main button, a ticked checkbox or the track of
  /// a switch, and the tint of all others.
  final Color core;

  /// Text and icons.
  final Color ink;

  /// Secondary text, as the second line of a row.
  final Color inkMuted;

  /// The faintest text, as a hint or a disabled label.
  final Color inkFaint;

  /// Text and icons on a filled surface in light mode. In dark mode the same as
  /// [ink].
  final Color onSolid;

  /// The colour for information: the accent colour, or a blue when that is
  /// close to a status colour.
  final Color info;

  /// The colour for success.
  final Color success;

  /// The colour for a warning.
  final Color warning;

  /// The colour for an error or an action that destroys something.
  final Color danger;

  /// What [core] is for [info].
  final Color infoCore;

  /// What [core] is for [success].
  final Color successCore;

  /// What [core] is for [warning].
  final Color warningCore;

  /// What [core] is for [danger].
  final Color dangerCore;

  /// Whether these are the colours of dark mode.
  bool get isDark => brightness == Brightness.dark;

  /// The old name of [isDark].
  @Deprecated('Use isDark. This was deprecated after hologram_ui 5.1.3.')
  bool get isNight => isDark;

  /// The thin line between rows.
  Color get rule => light.withValues(alpha: isDark ? 0.16 : 0.22);

  /// The colour for a [tone]; null gives [light].
  Color toneLight(HologramTone? tone) => switch (tone) {
    null => light,
    HologramTone.info => info,
    HologramTone.success => success,
    HologramTone.warning => warning,
    HologramTone.danger => danger,
  };

  /// Whether filled surfaces are dark with white text, in light mode with
  /// [HologramLightModeStyle.ink].
  bool get inkInLightMode =>
      !isDark && lightModeStyle == HologramLightModeStyle.ink;

  /// The old name of [inkInLightMode].
  @Deprecated(
    'Use inkInLightMode. This was deprecated after hologram_ui 5.1.3.',
  )
  bool get inkByDay => inkInLightMode;

  /// What [core] is for a [tone]; null gives [core].
  Color toneCore(HologramTone? tone) => switch (tone) {
    null => core,
    HologramTone.info => infoCore,
    HologramTone.success => successCore,
    HologramTone.warning => warningCore,
    HologramTone.danger => dangerCore,
  };

  /// A copy with the given colours replaced.
  HologramColors copyWith({
    Brightness? brightness,
    Color? room,
    Color? panel,
    Color? light,
    Color? core,
    Color? ink,
    Color? inkMuted,
    Color? inkFaint,
    Color? onSolid,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? infoCore,
    Color? successCore,
    Color? warningCore,
    Color? dangerCore,
    HologramLightModeStyle? lightModeStyle,
    @Deprecated(
      'Use lightModeStyle. This was deprecated after hologram_ui 5.1.3.',
    )
    HologramLightModeStyle? dayStyle,
  }) => HologramColors(
    brightness: brightness ?? this.brightness,
    room: room ?? this.room,
    panel: panel ?? this.panel,
    light: light ?? this.light,
    core: core ?? this.core,
    ink: ink ?? this.ink,
    inkMuted: inkMuted ?? this.inkMuted,
    inkFaint: inkFaint ?? this.inkFaint,
    onSolid: onSolid ?? this.onSolid,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    infoCore: infoCore ?? this.infoCore,
    successCore: successCore ?? this.successCore,
    warningCore: warningCore ?? this.warningCore,
    dangerCore: dangerCore ?? this.dangerCore,
    lightModeStyle: lightModeStyle ?? dayStyle ?? this.lightModeStyle,
  );

  /// Colours between [a] and [b].
  static HologramColors lerp(HologramColors a, HologramColors b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    return HologramColors(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      room: c(a.room, b.room),
      panel: c(a.panel, b.panel),
      light: c(a.light, b.light),
      core: c(a.core, b.core),
      ink: c(a.ink, b.ink),
      inkMuted: c(a.inkMuted, b.inkMuted),
      inkFaint: c(a.inkFaint, b.inkFaint),
      onSolid: c(a.onSolid, b.onSolid),
      info: c(a.info, b.info),
      success: c(a.success, b.success),
      warning: c(a.warning, b.warning),
      danger: c(a.danger, b.danger),
      infoCore: c(a.infoCore, b.infoCore),
      successCore: c(a.successCore, b.successCore),
      warningCore: c(a.warningCore, b.warningCore),
      dangerCore: c(a.dangerCore, b.dangerCore),
      lightModeStyle: t < 0.5 ? a.lightModeStyle : b.lightModeStyle,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HologramColors &&
      other.brightness == brightness &&
      other.room == room &&
      other.panel == panel &&
      other.light == light &&
      other.core == core &&
      other.ink == ink &&
      other.inkMuted == inkMuted &&
      other.inkFaint == inkFaint &&
      other.onSolid == onSolid &&
      other.info == info &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger &&
      other.infoCore == infoCore &&
      other.successCore == successCore &&
      other.warningCore == warningCore &&
      other.dangerCore == dangerCore &&
      other.lightModeStyle == lightModeStyle;

  @override
  int get hashCode => Object.hash(
    brightness,
    room,
    panel,
    light,
    core,
    ink,
    inkMuted,
    inkFaint,
    onSolid,
    info,
    success,
    warning,
    danger,
    infoCore,
    successCore,
    warningCore,
    dangerCore,
    lightModeStyle,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('room', room))
      ..add(ColorProperty('light', light))
      ..add(ColorProperty('ink', ink))
      ..add(
        EnumProperty<HologramLightModeStyle>(
          'lightModeStyle',
          lightModeStyle,
          defaultValue: defaultLightModeStyle,
        ),
      );
  }
}

/// How filled surfaces look in light mode, as the main button, a ticked
/// checkbox, or the track of a switch or a slider.
///
/// {@category Theme}
enum HologramLightModeStyle {
  /// Bright, with dark text and light knobs.
  vivid,

  /// Dark, with white text and dark knobs, as printed on paper.
  ink,
}

/// The old name of [HologramLightModeStyle].
///
/// {@category Theme}
@Deprecated(
  'Use HologramLightModeStyle. This was deprecated after hologram_ui 5.1.3.',
)
typedef HologramDayStyle = HologramLightModeStyle;

/// A status, which gives a component its colour.
///
/// {@category Theme}
enum HologramTone {
  /// Information, in the accent colour.
  info,

  /// Success.
  success,

  /// A warning.
  warning,

  /// An error, or an action that destroys something.
  danger,
}

double _min(double a, double b) => a < b ? a : b;

/// The hues of the statuses, each moved away from the accent colour where they
/// would be too close.
({double info, double success, double warning, double danger}) _statusHues(
  double hue,
) {
  double apart(double a, double b) => (((a - b + 540) % 360) - 180).abs();
  double away(double status, double gap, double step) {
    final d = ((hue - status + 540) % 360) - 180; // signed, -180..180
    if (d.abs() >= gap) return status;
    return status - (d >= 0 ? step : -step);
  }

  final success = away(150, 30, 22);
  final warning = away(80, 25, 14);
  final danger = away(25, 40, 5);
  // Info is the hue's own light, unless the hue is near a status's own:
  // then it is blue, so that a note never reads as a warning or a fault.
  final near = [success, warning, danger].any((s) => apart(hue, s) < 45);
  return (
    info: near ? 250 : hue,
    success: success,
    warning: warning,
    danger: danger,
  );
}
