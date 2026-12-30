import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Polariscope's colours: the plastic, and the text and the lines on it.
///
/// The colours of the bands aren't here. They come from the material.
///
/// {@category Theme}
@immutable
class PolariscopeColors with Diagnosticable {
  /// Colours with every value given.
  const PolariscopeColors({
    required this.brightness,
    required this.stage,
    required this.plate,
    required this.raised,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.rule,
    required this.key,
    required this.onKey,
    required this.info,
    required this.success,
    required this.warning,
    required this.danger,
    required this.onDanger,
    required this.annealed,
    required this.annealedInk,
    required this.scrim,
    required this.selection,
  });

  /// Dark mode: black plastic.
  const PolariscopeColors.dark()
    : brightness = Brightness.dark,
      stage = const Color(0xFF050607),
      plate = const Color(0xFF0B0D0F),
      raised = const Color(0xFF0F1114),
      ink = const Color(0xFFEEF1F4),
      inkSoft = const Color(0xFFC3CAD1),
      inkFaint = const Color(0xFF6F7780),
      rule = const Color(0xFF22262B),
      key = const Color(0xFFE9EDF1),
      onKey = const Color(0xFF0B0D10),
      info = const Color(0xFFA3D3FF),
      success = const Color(0xFF79DFB0),
      warning = const Color(0xFFFFCF7A),
      danger = const Color(0xFFFFAEAE),
      onDanger = const Color(0xFF1B0B0D),
      annealed = const Color(0xFF191C20),
      annealedInk = const Color(0xFF6C737C),
      scrim = const Color(0xAA000000),
      selection = const Color(0x10FFFFFF);

  /// Light mode: white plastic.
  const PolariscopeColors.light()
    : brightness = Brightness.light,
      stage = const Color(0xFFEBEAE5),
      plate = const Color(0xFFFBFBF9),
      raised = const Color(0xFFFFFFFF),
      ink = const Color(0xFF14171A),
      inkSoft = const Color(0xFF434B54),
      inkFaint = const Color(0xFF7D848C),
      rule = const Color(0xFFDAD9D3),
      key = const Color(0xFF16191C),
      onKey = const Color(0xFFFBFBF9),
      info = const Color(0xFF0F4785),
      success = const Color(0xFF07543E),
      warning = const Color(0xFF6E4000),
      danger = const Color(0xFF941229),
      onDanger = const Color(0xFFFFFFFF),
      annealed = const Color(0xFFE2E2DE),
      annealedInk = const Color(0xFF8B9096),
      scrim = const Color(0x88111111),
      selection = const Color(0x0B000000);

  /// The old name of [PolariscopeColors.dark].
  @Deprecated(
    'Use PolariscopeColors.dark. This was deprecated after polariscope_ui 5.1.1.',
  )
  const PolariscopeColors.night() : this.dark();

  /// The old name of [PolariscopeColors.light].
  @Deprecated(
    'Use PolariscopeColors.light. This was deprecated after polariscope_ui 5.1.1.',
  )
  const PolariscopeColors.day() : this.light();

  /// Colours for [brightness] from a few of your own; the others are
  /// Polariscope's.
  ///
  /// The text on your [key] is dark or light, whichever is easier to read,
  /// unless you give [onKey].
  factory PolariscopeColors.from({
    required Brightness brightness,
    Color? key,
    Color? onKey,
    Color? stage,
    Color? plate,
    Color? ink,
    Color? danger,
  }) {
    final base = brightness == Brightness.dark
        ? const PolariscopeColors.dark()
        : const PolariscopeColors.light();
    return base.copyWith(
      key: key,
      onKey: onKey ?? (key == null ? null : _onColor(key)),
      stage: stage,
      plate: plate,
      raised: plate,
      ink: ink,
      danger: danger,
    );
  }

  static Color _onColor(Color c) => c.computeLuminance() > 0.35
      ? const Color(0xFF0B0D10)
      : const Color(0xFFFBFBF9);

  /// Light or dark.
  final Brightness brightness;

  /// The page.
  final Color stage;

  /// Cards, menus and bars.
  final Color plate;

  /// What opens or lies over the page, such as a dialog, a sheet or a toast.
  final Color raised;

  /// Text and icons.
  final Color ink;

  /// Secondary text.
  final Color inkSoft;

  /// Hints and disabled text.
  final Color inkFaint;

  /// The lines between rows.
  final Color rule;

  /// The main button, and what is selected.
  final Color key;

  /// Text on [key].
  final Color onKey;

  /// Information.
  final Color info;

  /// Success.
  final Color success;

  /// Warning.
  final Color warning;

  /// Errors, and actions that destroy something.
  final Color danger;

  /// Text on [danger].
  final Color onDanger;

  /// The background of a disabled component.
  final Color annealed;

  /// Text on [annealed].
  final Color annealedInk;

  /// The colour over the page behind a dialog.
  final Color scrim;

  /// A light background, such as that of every second row of a table.
  final Color selection;

  /// Whether this is a light palette.
  bool get isLight => brightness == Brightness.light;

  /// The old name of [isLight].
  @Deprecated('Use isLight. This was deprecated after polariscope_ui 5.1.1.')
  bool get isDay => isLight;

  /// A copy with the given colours replaced.
  PolariscopeColors copyWith({
    Brightness? brightness,
    Color? stage,
    Color? plate,
    Color? raised,
    Color? ink,
    Color? inkSoft,
    Color? inkFaint,
    Color? rule,
    Color? key,
    Color? onKey,
    Color? info,
    Color? success,
    Color? warning,
    Color? danger,
    Color? onDanger,
    Color? annealed,
    Color? annealedInk,
    Color? scrim,
    Color? selection,
  }) => PolariscopeColors(
    brightness: brightness ?? this.brightness,
    stage: stage ?? this.stage,
    plate: plate ?? this.plate,
    raised: raised ?? this.raised,
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    inkFaint: inkFaint ?? this.inkFaint,
    rule: rule ?? this.rule,
    key: key ?? this.key,
    onKey: onKey ?? this.onKey,
    info: info ?? this.info,
    success: success ?? this.success,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    onDanger: onDanger ?? this.onDanger,
    annealed: annealed ?? this.annealed,
    annealedInk: annealedInk ?? this.annealedInk,
    scrim: scrim ?? this.scrim,
    selection: selection ?? this.selection,
  );

  @override
  bool operator ==(Object other) =>
      other is PolariscopeColors &&
      other.brightness == brightness &&
      other.stage == stage &&
      other.plate == plate &&
      other.raised == raised &&
      other.ink == ink &&
      other.inkSoft == inkSoft &&
      other.inkFaint == inkFaint &&
      other.rule == rule &&
      other.key == key &&
      other.onKey == onKey &&
      other.info == info &&
      other.success == success &&
      other.warning == warning &&
      other.danger == danger &&
      other.onDanger == onDanger &&
      other.annealed == annealed &&
      other.annealedInk == annealedInk &&
      other.scrim == scrim &&
      other.selection == selection;

  @override
  int get hashCode => Object.hashAll([
    brightness,
    stage,
    plate,
    raised,
    ink,
    inkSoft,
    inkFaint,
    rule,
    key,
    onKey,
    info,
    success,
    warning,
    danger,
    onDanger,
    annealed,
    annealedInk,
    scrim,
    selection,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Brightness>('brightness', brightness))
      ..add(ColorProperty('stage', stage))
      ..add(ColorProperty('plate', plate))
      ..add(ColorProperty('ink', ink))
      ..add(ColorProperty('key', key));
  }
}
