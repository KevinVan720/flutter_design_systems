import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/lamps.dart';
import 'colors.dart';
import 'effects.dart';
import 'style.dart';
import 'text_theme.dart';

/// Backlit's theme: its walls and inks, the two lamps, how much of their light
/// shows, its type, and one look for each kind of part.
///
/// ```dart
/// BacklitApp(
///   theme: BacklitThemeData.light(),
///   darkTheme: BacklitThemeData.dark(
///     // Half the light in the whole app, and none on its switches.
///     effects: BacklitEffects.quiet,
///     switchStyle: BacklitEffects.plain.asStyle(),
///   ),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class BacklitThemeData with Diagnosticable {
  /// Every value given.
  BacklitThemeData({
    required this.colors,
    required this.textTheme,
    this.lamps = BacklitLamps.daylight,
    this.effects = BacklitEffects.full,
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
    this.floatingActionButtonStyle,
    this.linkStyle,
    this.toggleStyle,
    this.toolbarStyle,
    this.appBarStyle,
    this.paginationStyle,
    this.pageDotsStyle,
    this.stepStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.sheetStyle,
    this.bannerStyle,
    this.commandPaletteStyle,
    this.calendarStyle,
    this.pickerStyle,
    this.ratingStyle,
    this.fileUploadStyle,
  }) : glyphs = glyphs ?? backlitGlyphs;

  /// The dark look: light on a dark wall.
  factory BacklitThemeData.dark({
    BacklitLamps lamps = BacklitLamps.daylight,
    BacklitEffects effects = BacklitEffects.full,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    BacklitStyle? buttonStyle,
    BacklitStyle? iconButtonStyle,
    BacklitStyle? textFieldStyle,
    BacklitStyle? checkboxStyle,
    BacklitStyle? radioStyle,
    BacklitStyle? switchStyle,
    BacklitStyle? sliderStyle,
    BacklitStyle? selectStyle,
    BacklitStyle? menuStyle,
    BacklitStyle? tabStyle,
    BacklitStyle? segmentedStyle,
    BacklitStyle? chipStyle,
    BacklitStyle? cardStyle,
    BacklitStyle? listTileStyle,
    BacklitStyle? dialogStyle,
    BacklitStyle? toastStyle,
    BacklitStyle? progressStyle,
    BacklitStyle? navigationStyle,
    BacklitStyle? avatarStyle,
    BacklitStyle? floatingActionButtonStyle,
    BacklitStyle? linkStyle,
    BacklitStyle? toggleStyle,
    BacklitStyle? toolbarStyle,
    BacklitStyle? appBarStyle,
    BacklitStyle? paginationStyle,
    BacklitStyle? pageDotsStyle,
    BacklitStyle? stepStyle,
    BacklitStyle? tooltipStyle,
    BacklitStyle? popoverStyle,
    BacklitStyle? sheetStyle,
    BacklitStyle? bannerStyle,
    BacklitStyle? commandPaletteStyle,
    BacklitStyle? calendarStyle,
    BacklitStyle? pickerStyle,
    BacklitStyle? ratingStyle,
    BacklitStyle? fileUploadStyle,
  }) => BacklitThemeData(
    colors: BacklitColors.dark,
    textTheme: BacklitTextTheme.from(BacklitColors.dark, typeface: typeface),
    lamps: lamps,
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
    floatingActionButtonStyle: floatingActionButtonStyle,
    linkStyle: linkStyle,
    toggleStyle: toggleStyle,
    toolbarStyle: toolbarStyle,
    appBarStyle: appBarStyle,
    paginationStyle: paginationStyle,
    pageDotsStyle: pageDotsStyle,
    stepStyle: stepStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    sheetStyle: sheetStyle,
    bannerStyle: bannerStyle,
    commandPaletteStyle: commandPaletteStyle,
    calendarStyle: calendarStyle,
    pickerStyle: pickerStyle,
    ratingStyle: ratingStyle,
    fileUploadStyle: fileUploadStyle,
  );

  /// The light look: light on a pale wall, where it is a tint.
  factory BacklitThemeData.light({
    BacklitLamps lamps = BacklitLamps.daylight,
    BacklitEffects effects = BacklitEffects.full,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    BacklitStyle? buttonStyle,
    BacklitStyle? iconButtonStyle,
    BacklitStyle? textFieldStyle,
    BacklitStyle? checkboxStyle,
    BacklitStyle? radioStyle,
    BacklitStyle? switchStyle,
    BacklitStyle? sliderStyle,
    BacklitStyle? selectStyle,
    BacklitStyle? menuStyle,
    BacklitStyle? tabStyle,
    BacklitStyle? segmentedStyle,
    BacklitStyle? chipStyle,
    BacklitStyle? cardStyle,
    BacklitStyle? listTileStyle,
    BacklitStyle? dialogStyle,
    BacklitStyle? toastStyle,
    BacklitStyle? progressStyle,
    BacklitStyle? navigationStyle,
    BacklitStyle? avatarStyle,
    BacklitStyle? floatingActionButtonStyle,
    BacklitStyle? linkStyle,
    BacklitStyle? toggleStyle,
    BacklitStyle? toolbarStyle,
    BacklitStyle? appBarStyle,
    BacklitStyle? paginationStyle,
    BacklitStyle? pageDotsStyle,
    BacklitStyle? stepStyle,
    BacklitStyle? tooltipStyle,
    BacklitStyle? popoverStyle,
    BacklitStyle? sheetStyle,
    BacklitStyle? bannerStyle,
    BacklitStyle? commandPaletteStyle,
    BacklitStyle? calendarStyle,
    BacklitStyle? pickerStyle,
    BacklitStyle? ratingStyle,
    BacklitStyle? fileUploadStyle,
  }) => BacklitThemeData(
    colors: BacklitColors.light,
    textTheme: BacklitTextTheme.from(BacklitColors.light, typeface: typeface),
    lamps: lamps,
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
    floatingActionButtonStyle: floatingActionButtonStyle,
    linkStyle: linkStyle,
    toggleStyle: toggleStyle,
    toolbarStyle: toolbarStyle,
    appBarStyle: appBarStyle,
    paginationStyle: paginationStyle,
    pageDotsStyle: pageDotsStyle,
    stepStyle: stepStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    sheetStyle: sheetStyle,
    bannerStyle: bannerStyle,
    commandPaletteStyle: commandPaletteStyle,
    calendarStyle: calendarStyle,
    pickerStyle: pickerStyle,
    ratingStyle: ratingStyle,
    fileUploadStyle: fileUploadStyle,
  );

  /// The walls, panels, openings and inks.
  final BacklitColors colors;

  /// The type.
  final BacklitTextTheme textTheme;

  /// The two lamps behind every piece.
  final BacklitLamps lamps;

  /// The levers of the light; a value left null is [BacklitEffects.full]'s.
  final BacklitEffects effects;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [BacklitButton]'s look.
  final BacklitStyle? buttonStyle;

  /// Every [BacklitIconButton]'s look.
  final BacklitStyle? iconButtonStyle;

  /// Every [BacklitTextField]'s look.
  final BacklitStyle? textFieldStyle;

  /// Every [BacklitCheckbox]'s look.
  final BacklitStyle? checkboxStyle;

  /// Every [BacklitRadio]'s look.
  final BacklitStyle? radioStyle;

  /// Every [BacklitSwitch]'s look.
  final BacklitStyle? switchStyle;

  /// Every [BacklitSlider]'s look.
  final BacklitStyle? sliderStyle;

  /// Every [BacklitSelect]'s field.
  final BacklitStyle? selectStyle;

  /// Every menu's look: an [BacklitMenu]'s and an [BacklitSelect]'s.
  final BacklitStyle? menuStyle;

  /// Every [BacklitTabBar]'s look.
  final BacklitStyle? tabStyle;

  /// Every [BacklitSegmentedButton]'s look.
  final BacklitStyle? segmentedStyle;

  /// Every [BacklitChip]'s look.
  final BacklitStyle? chipStyle;

  /// Every [BacklitCard]'s look.
  final BacklitStyle? cardStyle;

  /// Every [BacklitListTile]'s look.
  final BacklitStyle? listTileStyle;

  /// Every [BacklitDialog]'s look.
  final BacklitStyle? dialogStyle;

  /// Every toast's look.
  final BacklitStyle? toastStyle;

  /// Every [BacklitProgressBar]'s and [BacklitSpinner]'s look.
  final BacklitStyle? progressStyle;

  /// Every [BacklitScaffold]'s places.
  final BacklitStyle? navigationStyle;

  /// Every [BacklitAvatar]'s look.
  final BacklitStyle? avatarStyle;

  /// Every [BacklitFloatingActionButton]'s look.
  final BacklitStyle? floatingActionButtonStyle;

  /// Every [BacklitLink]'s and [BacklitBreadcrumb]'s words.
  final BacklitStyle? linkStyle;

  /// Every [BacklitToggleGroup]'s look.
  final BacklitStyle? toggleStyle;

  /// Every [BacklitToolbar]'s bar.
  final BacklitStyle? toolbarStyle;

  /// Every [BacklitAppBar]'s bar.
  final BacklitStyle? appBarStyle;

  /// Every [BacklitPagination]'s look.
  final BacklitStyle? paginationStyle;

  /// Every [BacklitPageDots]' look.
  final BacklitStyle? pageDotsStyle;

  /// Every [BacklitStepProgress]' look.
  final BacklitStyle? stepStyle;

  /// Every [BacklitTooltip]'s look.
  final BacklitStyle? tooltipStyle;

  /// Every [BacklitPopover]'s, [BacklitHoverCard]'s and [BacklitTour]'s
  /// card.
  final BacklitStyle? popoverStyle;

  /// Every sheet's look: an [BacklitSheet]'s, an [BacklitSideSheet]'s and an
  /// [BacklitActionSheet]'s.
  final BacklitStyle? sheetStyle;

  /// Every [BacklitBanner]'s look.
  final BacklitStyle? bannerStyle;

  /// Every [BacklitCommandPalette]'s look.
  final BacklitStyle? commandPaletteStyle;

  /// Every [BacklitCalendar]'s look, in the date pickers too.
  final BacklitStyle? calendarStyle;

  /// Every [BacklitRulerPicker]'s, [BacklitDialPicker]'s and
  /// [BacklitWheelPicker]'s look.
  final BacklitStyle? pickerStyle;

  /// Every [BacklitRating]'s look.
  final BacklitStyle? ratingStyle;

  /// Every [BacklitFileUpload]'s look.
  final BacklitStyle? fileUploadStyle;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// A copy with the values given changed.
  BacklitThemeData copyWith({
    BacklitColors? colors,
    BacklitTextTheme? textTheme,
    BacklitLamps? lamps,
    BacklitEffects? effects,
    RawGlyphs? glyphs,
    BacklitStyle? buttonStyle,
    BacklitStyle? iconButtonStyle,
    BacklitStyle? textFieldStyle,
    BacklitStyle? checkboxStyle,
    BacklitStyle? radioStyle,
    BacklitStyle? switchStyle,
    BacklitStyle? sliderStyle,
    BacklitStyle? selectStyle,
    BacklitStyle? menuStyle,
    BacklitStyle? tabStyle,
    BacklitStyle? segmentedStyle,
    BacklitStyle? chipStyle,
    BacklitStyle? cardStyle,
    BacklitStyle? listTileStyle,
    BacklitStyle? dialogStyle,
    BacklitStyle? toastStyle,
    BacklitStyle? progressStyle,
    BacklitStyle? navigationStyle,
    BacklitStyle? avatarStyle,
    BacklitStyle? floatingActionButtonStyle,
    BacklitStyle? linkStyle,
    BacklitStyle? toggleStyle,
    BacklitStyle? toolbarStyle,
    BacklitStyle? appBarStyle,
    BacklitStyle? paginationStyle,
    BacklitStyle? pageDotsStyle,
    BacklitStyle? stepStyle,
    BacklitStyle? tooltipStyle,
    BacklitStyle? popoverStyle,
    BacklitStyle? sheetStyle,
    BacklitStyle? bannerStyle,
    BacklitStyle? commandPaletteStyle,
    BacklitStyle? calendarStyle,
    BacklitStyle? pickerStyle,
    BacklitStyle? ratingStyle,
    BacklitStyle? fileUploadStyle,
  }) => BacklitThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? this.textTheme,
    lamps: lamps ?? this.lamps,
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
    floatingActionButtonStyle:
        floatingActionButtonStyle ?? this.floatingActionButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    toggleStyle: toggleStyle ?? this.toggleStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    stepStyle: stepStyle ?? this.stepStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    pickerStyle: pickerStyle ?? this.pickerStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
  );

  /// The line of keyboard focus.
  Color get focusLine => lamps.focusLine(colors.brightness);

  List<Object?> get _all => [
    colors,
    textTheme,
    lamps,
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
    floatingActionButtonStyle,
    linkStyle,
    toggleStyle,
    toolbarStyle,
    appBarStyle,
    paginationStyle,
    pageDotsStyle,
    stepStyle,
    tooltipStyle,
    popoverStyle,
    sheetStyle,
    bannerStyle,
    commandPaletteStyle,
    calendarStyle,
    pickerStyle,
    ratingStyle,
    fileUploadStyle,
  ];

  @override
  bool operator ==(Object other) =>
      other is BacklitThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<BacklitColors>('colors', colors))
      ..add(DiagnosticsProperty<BacklitLamps>('lamps', lamps))
      ..add(DiagnosticsProperty<BacklitEffects>('effects', effects));
  }
}

/// Gives a subtree Backlit's theme.
///
/// {@category Theme}
class BacklitTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const BacklitTheme({super.key, required this.data, required this.child});

  /// The theme.
  final BacklitThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of Backlit's parts: 44 by 44 for a finger, 24
  /// by 24 for a pointer. A part drawn smaller takes a tap over that much round
  /// it. [BacklitTheme] declares them unless a `RawTapTargetScope` over it
  /// declares the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: BacklitApp(...))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final BacklitThemeData _fallback = BacklitThemeData.dark();

  /// The theme above [context], or the dark one when there is none.
  static BacklitThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static BacklitThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_BacklitScope>()?.theme.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final themed = _BacklitScope(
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
    properties.add(DiagnosticsProperty<BacklitThemeData>('data', data));
  }
}

class _BacklitScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _BacklitScope({required this.theme, required super.child});

  final BacklitTheme theme;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      BacklitTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_BacklitScope old) => theme.data != old.theme.data;
}
