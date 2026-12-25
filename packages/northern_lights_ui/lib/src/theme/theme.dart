import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/lights.dart';
import '../parts/button.dart';
import '../parts/card.dart';
import '../parts/chip.dart';
import '../parts/choices.dart';
import '../parts/dialog.dart';
import '../parts/kit.dart';
import '../parts/list_tile.dart';
import '../parts/navigation.dart';
import '../parts/progress.dart';
import '../parts/segmented.dart';
import '../parts/select.dart';
import '../parts/slider.dart';
import '../parts/tabs.dart';
import '../parts/text_field.dart';
import 'colors.dart';
import 'effects.dart';
import 'style.dart';
import 'text_theme.dart';

/// Northern Lights' theme: its greys, its eight colours of light, how much of
/// them shows, its type, and one look for each kind of part.
///
/// ```dart
/// AuroraApp(
///   theme: AuroraThemeData.light(),
///   darkTheme: AuroraThemeData.dark(
///     // Half the light in the whole app, and none on its switches.
///     effects: AuroraEffects.quiet,
///     switchStyle: AuroraEffects.plain.asStyle(),
///   ),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class AuroraThemeData with Diagnosticable {
  /// Every value given.
  AuroraThemeData({
    required this.colors,
    required this.textTheme,
    this.lights = AuroraLights.boreal,
    this.effects = AuroraEffects.full,
    RawGlyphs? glyphs,
    this.buttonStyle,
    this.iconButtonStyle,
    this.textFieldStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.sliderStyle,
    this.selectStyle,
    this.menuStyle,
    this.tabStyle,
    this.segmentedStyle,
    this.chipStyle,
    this.cardStyle,
    this.listTileStyle,
    this.dialogStyle,
    this.toastStyle,
    this.progressStyle,
    this.navigationStyle,
    this.avatarStyle,
  }) : glyphs = glyphs ?? auroraGlyphs;

  /// The look by night, its home.
  factory AuroraThemeData.dark({
    AuroraLights lights = AuroraLights.boreal,
    AuroraEffects effects = AuroraEffects.full,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    AuroraStyle? buttonStyle,
    AuroraStyle? iconButtonStyle,
    AuroraStyle? textFieldStyle,
    AuroraStyle? checkboxStyle,
    AuroraStyle? radioStyle,
    AuroraStyle? switchStyle,
    AuroraStyle? sliderStyle,
    AuroraStyle? selectStyle,
    AuroraStyle? menuStyle,
    AuroraStyle? tabStyle,
    AuroraStyle? segmentedStyle,
    AuroraStyle? chipStyle,
    AuroraStyle? cardStyle,
    AuroraStyle? listTileStyle,
    AuroraStyle? dialogStyle,
    AuroraStyle? toastStyle,
    AuroraStyle? progressStyle,
    AuroraStyle? navigationStyle,
    AuroraStyle? avatarStyle,
  }) => AuroraThemeData(
    colors: AuroraColors.dark,
    textTheme: AuroraTextTheme.from(AuroraColors.dark, typeface: typeface),
    lights: lights,
    effects: effects,
    glyphs: glyphs,
    buttonStyle: buttonStyle,
    iconButtonStyle: iconButtonStyle,
    textFieldStyle: textFieldStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    sliderStyle: sliderStyle,
    selectStyle: selectStyle,
    menuStyle: menuStyle,
    tabStyle: tabStyle,
    segmentedStyle: segmentedStyle,
    chipStyle: chipStyle,
    cardStyle: cardStyle,
    listTileStyle: listTileStyle,
    dialogStyle: dialogStyle,
    toastStyle: toastStyle,
    progressStyle: progressStyle,
    navigationStyle: navigationStyle,
    avatarStyle: avatarStyle,
  );

  /// The look by day: colours lie on white as pigment.
  factory AuroraThemeData.light({
    AuroraLights lights = AuroraLights.boreal,
    AuroraEffects effects = AuroraEffects.full,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    AuroraStyle? buttonStyle,
    AuroraStyle? iconButtonStyle,
    AuroraStyle? textFieldStyle,
    AuroraStyle? checkboxStyle,
    AuroraStyle? radioStyle,
    AuroraStyle? switchStyle,
    AuroraStyle? sliderStyle,
    AuroraStyle? selectStyle,
    AuroraStyle? menuStyle,
    AuroraStyle? tabStyle,
    AuroraStyle? segmentedStyle,
    AuroraStyle? chipStyle,
    AuroraStyle? cardStyle,
    AuroraStyle? listTileStyle,
    AuroraStyle? dialogStyle,
    AuroraStyle? toastStyle,
    AuroraStyle? progressStyle,
    AuroraStyle? navigationStyle,
    AuroraStyle? avatarStyle,
  }) => AuroraThemeData(
    colors: AuroraColors.light,
    textTheme: AuroraTextTheme.from(AuroraColors.light, typeface: typeface),
    lights: lights,
    effects: effects,
    glyphs: glyphs,
    buttonStyle: buttonStyle,
    iconButtonStyle: iconButtonStyle,
    textFieldStyle: textFieldStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    sliderStyle: sliderStyle,
    selectStyle: selectStyle,
    menuStyle: menuStyle,
    tabStyle: tabStyle,
    segmentedStyle: segmentedStyle,
    chipStyle: chipStyle,
    cardStyle: cardStyle,
    listTileStyle: listTileStyle,
    dialogStyle: dialogStyle,
    toastStyle: toastStyle,
    progressStyle: progressStyle,
    navigationStyle: navigationStyle,
    avatarStyle: avatarStyle,
  );

  /// The greys and inks.
  final AuroraColors colors;

  /// The type.
  final AuroraTextTheme textTheme;

  /// The eight colours that live in every edge.
  final AuroraLights lights;

  /// The levers of the light; a value left null is [AuroraEffects.full]'s.
  final AuroraEffects effects;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [AuroraButton]'s look.
  final AuroraStyle? buttonStyle;

  /// Every [AuroraIconButton]'s look.
  final AuroraStyle? iconButtonStyle;

  /// Every [AuroraTextField]'s look.
  final AuroraStyle? textFieldStyle;

  /// Every [AuroraCheckbox]'s look.
  final AuroraStyle? checkboxStyle;

  /// Every [AuroraRadio]'s look.
  final AuroraStyle? radioStyle;

  /// Every [AuroraSwitch]'s look.
  final AuroraStyle? switchStyle;

  /// Every [AuroraSlider]'s look.
  final AuroraStyle? sliderStyle;

  /// Every [AuroraSelect]'s field.
  final AuroraStyle? selectStyle;

  /// Every menu's look: an [AuroraMenu]'s and an [AuroraSelect]'s.
  final AuroraStyle? menuStyle;

  /// Every [AuroraTabBar]'s look.
  final AuroraStyle? tabStyle;

  /// Every [AuroraSegmentedButton]'s look.
  final AuroraStyle? segmentedStyle;

  /// Every [AuroraChip]'s look.
  final AuroraStyle? chipStyle;

  /// Every [AuroraCard]'s look.
  final AuroraStyle? cardStyle;

  /// Every [AuroraListTile]'s look.
  final AuroraStyle? listTileStyle;

  /// Every [AuroraDialog]'s look.
  final AuroraStyle? dialogStyle;

  /// Every toast's look.
  final AuroraStyle? toastStyle;

  /// Every [AuroraProgressBar]'s and [AuroraSpinner]'s look.
  final AuroraStyle? progressStyle;

  /// Every [AuroraScaffold]'s places.
  final AuroraStyle? navigationStyle;

  /// Every [AuroraAvatar]'s look.
  final AuroraStyle? avatarStyle;

  /// Whether this is the look by night.
  bool get isNight => colors.isNight;

  /// A copy with the values given changed.
  AuroraThemeData copyWith({
    AuroraColors? colors,
    AuroraTextTheme? textTheme,
    AuroraLights? lights,
    AuroraEffects? effects,
    RawGlyphs? glyphs,
    AuroraStyle? buttonStyle,
    AuroraStyle? iconButtonStyle,
    AuroraStyle? textFieldStyle,
    AuroraStyle? checkboxStyle,
    AuroraStyle? radioStyle,
    AuroraStyle? switchStyle,
    AuroraStyle? sliderStyle,
    AuroraStyle? selectStyle,
    AuroraStyle? menuStyle,
    AuroraStyle? tabStyle,
    AuroraStyle? segmentedStyle,
    AuroraStyle? chipStyle,
    AuroraStyle? cardStyle,
    AuroraStyle? listTileStyle,
    AuroraStyle? dialogStyle,
    AuroraStyle? toastStyle,
    AuroraStyle? progressStyle,
    AuroraStyle? navigationStyle,
    AuroraStyle? avatarStyle,
  }) => AuroraThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? this.textTheme,
    lights: lights ?? this.lights,
    effects: effects ?? this.effects,
    glyphs: glyphs ?? this.glyphs,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    tabStyle: tabStyle ?? this.tabStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
  );

  List<Object?> get _all => [
    colors,
    textTheme,
    lights,
    effects,
    glyphs,
    buttonStyle,
    iconButtonStyle,
    textFieldStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    sliderStyle,
    selectStyle,
    menuStyle,
    tabStyle,
    segmentedStyle,
    chipStyle,
    cardStyle,
    listTileStyle,
    dialogStyle,
    toastStyle,
    progressStyle,
    navigationStyle,
    avatarStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is AuroraThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AuroraColors>('colors', colors))
      ..add(DiagnosticsProperty<AuroraLights>('lights', lights))
      ..add(DiagnosticsProperty<AuroraEffects>('effects', effects));
  }
}

/// Gives a subtree Northern Lights' theme.
///
/// {@category Theme}
class AuroraTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const AuroraTheme({super.key, required this.data, required this.child});

  /// The theme.
  final AuroraThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of Northern Lights' parts: 44 by 44 for a finger, 24
  /// by 24 for a pointer. A part drawn smaller takes a tap over that much round
  /// it. [AuroraTheme] declares them unless a `RawTapTargetScope` over it
  /// declares the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: AuroraApp(...))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final AuroraThemeData _fallback = AuroraThemeData.dark();

  /// The theme above [context], or the one by night when there is none.
  static AuroraThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static AuroraThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AuroraScope>()?.theme.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final themed = _AuroraScope(
      theme: this,
      child: IconTheme(
        data: IconThemeData(
          color: colors.ink,
          size: 18,
          applyTextScaling: true,
        ),
        child: DefaultSelectionStyle(
          cursorColor: colors.ink,
          selectionColor: colors.ink.withValues(alpha: 0.2),
          child: DefaultTextStyle(
            style: data.textTheme.body,
            child: RawTypefaceScope.merge(
              typefaces: [data.textTheme.typeface],
              child: child,
            ),
          ),
        ),
      ),
    );
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<AuroraThemeData>('data', data));
  }
}

class _AuroraScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _AuroraScope({required this.theme, required super.child});

  final AuroraTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AuroraTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_AuroraScope old) => theme.data != old.theme.data;
}
