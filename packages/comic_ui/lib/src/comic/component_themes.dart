import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The style of a component: its colours, line, shape, spacing and text, each
/// for the states it is in, as Material's `ButtonStyle`. This is ui_core's
/// [RawStyle].
///
/// A component takes a value from its own `style:` first, then from its style
/// in `ComicThemeData.components`, then from the theme. Null leaves it to the
/// next one.
///
/// Its `style` says which values it doesn't use, and which it uses besides the
/// colours, the line, the shape, the sizes, the padding and the text style.
///
/// ```dart
/// ComicChip(
///   Text('Jazz'),
///   onPressed: () {},
///   style: ComicStyle(
///     shape: WidgetStateProperty.resolveWith(
///       (states) => states.contains(WidgetState.pressed)
///           ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8)))
///           : const RoundedRectangleBorder(),
///     ),
///     padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20)),
///   ),
/// )
/// ```
typedef ComicStyle = RawStyle;

/// The styles of all components, as `ThemeData` has Material's. Pass them as
/// `ComicThemeData.components`.
///
/// A component's own `style:` wins over the one here.
///
/// ```dart
/// final theme = ComicThemeData(
///   components: const ComicComponentThemes(
///     filledButtonStyle: ComicStyle(padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 28))),
///     cardStyle: ComicStyle(padding: WidgetStatePropertyAll(EdgeInsets.all(24))),
///   ),
/// );
/// ```
@immutable
class ComicComponentThemes with Diagnosticable {
  /// The given styles; the others are empty.
  const ComicComponentThemes({
    this.filledButtonStyle = const ComicStyle(),
    this.buttonStyle = const ComicStyle(),
    this.textButtonStyle = const ComicStyle(),
    this.iconButtonStyle = const ComicStyle(),
    this.checkboxStyle = const ComicStyle(),
    this.radioStyle = const ComicStyle(),
    this.switchStyle = const ComicStyle(),
    this.textFieldStyle = const ComicStyle(),
    this.chipStyle = const ComicStyle(),
    this.sliderStyle = const ComicStyle(),
    this.segmentedButtonStyle = const ComicStyle(),
    this.cardStyle = const ComicStyle(),
    this.dialogStyle = const ComicStyle(),
    this.sheetStyle = const ComicStyle(),
    this.menuStyle = const ComicStyle(),
    this.snackBarStyle = const ComicStyle(),
    this.tooltipStyle = const ComicStyle(),
    this.badgeStyle = const ComicStyle(),
    this.avatarStyle = const ComicStyle(),
    this.optionStyle = const ComicStyle(),
    this.stepperStyle = const ComicStyle(),
    this.datePickerStyle = const ComicStyle(),
    this.timePickerStyle = const ComicStyle(),
    this.listTileStyle = const ComicStyle(),
    this.listSectionStyle = const ComicStyle(),
    this.tableStyle = const ComicStyle(),
    this.treeStyle = const ComicStyle(),
    this.appBarStyle = const ComicStyle(),
    this.navigationBarStyle = const ComicStyle(),
    this.navigationRailStyle = const ComicStyle(),
    this.navigationDrawerStyle = const ComicStyle(),
    this.tabBarStyle = const ComicStyle(),
    this.breadcrumbStyle = const ComicStyle(),
    this.paginationStyle = const ComicStyle(),
    this.stepProgressStyle = const ComicStyle(),
    this.bannerStyle = const ComicStyle(),
    this.toastStyle = const ComicStyle(),
    this.popoverStyle = const ComicStyle(),
    this.progressStyle = const ComicStyle(),
    this.meterStyle = const ComicStyle(),
    this.disclosureStyle = const ComicStyle(),
    this.sectionHeaderStyle = const ComicStyle(),
    this.tagStyle = const ComicStyle(),
    this.dividerStyle = const ComicStyle(),
    this.timelineStyle = const ComicStyle(),
    this.chartStyle = const ComicStyle(),
    this.panelStyle = const ComicStyle(),
    this.captionStyle = const ComicStyle(),
    this.balloonStyle = const ComicStyle(),
    this.burstStyle = const ComicStyle(),
    this.emptyStateStyle = const ComicStyle(),
    this.scaffoldStyle = const ComicStyle(),
    this.scrollAreaStyle = const ComicStyle(),
    this.splitButtonStyle = const ComicStyle(),
    this.fileUploadStyle = const ComicStyle(),
    this.ratingStyle = const ComicStyle(),
    this.animatedRowsStyle = const ComicStyle(),
    this.arrivingTextStyle = const ComicStyle(),
    this.codeBlockStyle = const ComicStyle(),
    this.counterStyle = const ComicStyle(),
    this.followEndStyle = const ComicStyle(),
    this.soundBarsStyle = const ComicStyle(),
    this.swapStyle = const ComicStyle(),
    this.workMarkStyle = const ComicStyle(),
    this.confirmStyle = const ComicStyle(),
    this.mentionsStyle = const ComicStyle(),
    this.imageViewerStyle = const ComicStyle(),
    this.boardStyle = const ComicStyle(),
  });

  /// The style of `ComicButton.filled`.
  final ComicStyle filledButtonStyle;

  /// The style of `ComicButton`.
  final ComicStyle buttonStyle;

  /// The style of `ComicButton.text` and of links.
  final ComicStyle textButtonStyle;

  /// The style of `ComicIconButton` and `ComicSendButton`.
  final ComicStyle iconButtonStyle;

  /// The style of `ComicCheckbox` and `ComicCheckRow`.
  final ComicStyle checkboxStyle;

  /// The style of `ComicRadioGroup` and `ComicChoices`.
  final ComicStyle radioStyle;

  /// The style of `ComicSwitch` and `ComicSwitchRow`.
  final ComicStyle switchStyle;

  /// The style of the text fields and of the other fields, such as
  /// `ComicTextField`, `ComicSelectField`, `ComicCombobox` and
  /// `ComicDateField`.
  final ComicStyle textFieldStyle;

  /// The style of `ComicChip` and `ComicGroupChip`.
  final ComicStyle chipStyle;

  /// The style of `ComicSlider` and `ComicRangeSlider`.
  final ComicStyle sliderStyle;

  /// The style of `ComicSegmentedButton`, `ComicToggleGroup` and
  /// `ComicButtonGroup`.
  final ComicStyle segmentedButtonStyle;

  /// The style of `ComicCard`, `ComicWell` and `ComicPictureCard`.
  final ComicStyle cardStyle;

  /// The style of `ComicDialog`.
  final ComicStyle dialogStyle;

  /// The style of `ComicBottomSheet`, `ComicSheet` and `ComicActionSheet`.
  final ComicStyle sheetStyle;

  /// The style of menus: `ComicMenu`, `ComicMenuBar`, `ComicCommand` and the
  /// list of a select.
  final ComicStyle menuStyle;

  /// The style of `ComicSnackBar`.
  final ComicStyle snackBarStyle;

  /// The style of `ComicTooltip`.
  final ComicStyle tooltipStyle;

  /// The style of `ComicBadge`.
  final ComicStyle badgeStyle;

  /// The style of `ComicAvatar`, `ComicAvatarGroup` and `ComicPerson`.
  final ComicStyle avatarStyle;

  /// The style of `ComicChoiceBox` and of the cells of a picker.
  final ComicStyle optionStyle;

  /// The style of the buttons in a `ComicNumberField`.
  final ComicStyle stepperStyle;

  /// The style of `ComicDatePicker`, `ComicCalendar` and
  /// `ComicDateRangePicker`.
  final ComicStyle datePickerStyle;

  /// The style of `ComicTimePicker` and `ComicWheelPicker`.
  final ComicStyle timePickerStyle;

  /// The style of rows: `ComicListTile`, `ComicTimedRow`, `ComicKvRow` and
  /// `ComicTotalRow`.
  final ComicStyle listTileStyle;

  /// The style of `ComicListSection` and `ComicList`.
  final ComicStyle listSectionStyle;

  /// The style of `ComicTable`, `ComicDataTable`, `ComicFacts` and
  /// `ComicDescriptionList`.
  final ComicStyle tableStyle;

  /// The style of the rows of a `ComicTreeView`.
  final ComicStyle treeStyle;

  /// The style of `ComicAppBar`.
  final ComicStyle appBarStyle;

  /// The style of `ComicNavigationBar`.
  final ComicStyle navigationBarStyle;

  /// The style of `ComicNavigationRail`.
  final ComicStyle navigationRailStyle;

  /// The style of `ComicNavigationDrawer`.
  final ComicStyle navigationDrawerStyle;

  /// The style of `ComicTabBar`.
  final ComicStyle tabBarStyle;

  /// The style of `ComicBreadcrumb`.
  final ComicStyle breadcrumbStyle;

  /// The style of `ComicPagination` and `ComicPageDots`.
  final ComicStyle paginationStyle;

  /// The style of `ComicStepProgress`.
  final ComicStyle stepProgressStyle;

  /// The style of `ComicBanner` and `ComicStatusView`.
  final ComicStyle bannerStyle;

  /// The style of `ComicToast`.
  final ComicStyle toastStyle;

  /// The style of `ComicPopover` and `ComicHoverCard`.
  final ComicStyle popoverStyle;

  /// The style of the progress indicators and of `ComicSkeleton`.
  final ComicStyle progressStyle;

  /// The style of `ComicMeter`.
  final ComicStyle meterStyle;

  /// The style of `ComicDisclosure`.
  final ComicStyle disclosureStyle;

  /// The style of `ComicSectionHeader` and `ComicPanelHead`.
  final ComicStyle sectionHeaderStyle;

  /// The style of `ComicTag`, `ComicLabel` and `ComicKbd`.
  final ComicStyle tagStyle;

  /// The style of `ComicDivider` and `ComicRuled`.
  final ComicStyle dividerStyle;

  /// The style of `ComicTimeline`.
  final ComicStyle timelineStyle;

  /// The style of the charts.
  final ComicStyle chartStyle;

  /// The style of `ComicPanel`, `ComicTier` and the panels made for one
  /// purpose.
  final ComicStyle panelStyle;

  /// The style of `ComicCaption`.
  final ComicStyle captionStyle;

  /// The style of `ComicBalloon`, `ComicThought`, `ComicSpeech` and
  /// `ComicReply`.
  final ComicStyle balloonStyle;

  /// The style of `ComicBurst`, `ComicPop` and `ComicStamp`.
  final ComicStyle burstStyle;

  /// The style of `ComicEmptyState`, `ComicLoadingState`, `ComicErrorState` and
  /// `ComicSuccessState`.
  final ComicStyle emptyStateStyle;

  /// The style of `ComicScaffold` and `ComicAppShell`.
  final ComicStyle scaffoldStyle;

  /// The style of the bar of a `ComicScrollArea`.
  final ComicStyle scrollAreaStyle;

  /// The style of `ComicSplitButton`.
  final ComicStyle splitButtonStyle;

  /// The style of `ComicFileUpload`.
  final ComicStyle fileUploadStyle;

  /// The style of `ComicRating` and `ComicStars`.
  final ComicStyle ratingStyle;

  /// The style of `ComicAnimatedRows`.
  final ComicStyle animatedRowsStyle;

  /// The style of `ComicArrivingText`.
  final ComicStyle arrivingTextStyle;

  /// The style of `ComicCodeBlock`.
  final ComicStyle codeBlockStyle;

  /// The style of `ComicCounter`.
  final ComicStyle counterStyle;

  /// The style of `ComicFollowEnd`.
  final ComicStyle followEndStyle;

  /// The style of `ComicSoundBars`.
  final ComicStyle soundBarsStyle;

  /// The style of `ComicSwap`.
  final ComicStyle swapStyle;

  /// The style of `ComicWorkMark`.
  final ComicStyle workMarkStyle;

  /// The style of `ComicSlideToConfirm` and `ComicHoldToConfirm`.
  final ComicStyle confirmStyle;

  /// The style of `ComicMentions`.
  final ComicStyle mentionsStyle;

  /// The style of the image viewer: `backgroundColor` is behind the picture,
  /// and `foregroundColor` and `textStyle` are for its text.
  final ComicStyle imageViewerStyle;

  /// The style of the cards of a `ComicBoard`.
  final ComicStyle boardStyle;

  static const List<String> _names = [
    'filledButtonStyle',
    'buttonStyle',
    'textButtonStyle',
    'iconButtonStyle',
    'checkboxStyle',
    'radioStyle',
    'switchStyle',
    'textFieldStyle',
    'chipStyle',
    'sliderStyle',
    'segmentedButtonStyle',
    'cardStyle',
    'dialogStyle',
    'sheetStyle',
    'menuStyle',
    'snackBarStyle',
    'tooltipStyle',
    'badgeStyle',
    'avatarStyle',
    'optionStyle',
    'stepperStyle',
    'datePickerStyle',
    'timePickerStyle',
    'listTileStyle',
    'listSectionStyle',
    'tableStyle',
    'treeStyle',
    'appBarStyle',
    'navigationBarStyle',
    'navigationRailStyle',
    'navigationDrawerStyle',
    'tabBarStyle',
    'breadcrumbStyle',
    'paginationStyle',
    'stepProgressStyle',
    'bannerStyle',
    'toastStyle',
    'popoverStyle',
    'progressStyle',
    'meterStyle',
    'disclosureStyle',
    'sectionHeaderStyle',
    'tagStyle',
    'dividerStyle',
    'timelineStyle',
    'chartStyle',
    'panelStyle',
    'captionStyle',
    'balloonStyle',
    'burstStyle',
    'emptyStateStyle',
    'scaffoldStyle',
    'scrollAreaStyle',
    'splitButtonStyle',
    'fileUploadStyle',
    'ratingStyle',
    'animatedRowsStyle',
    'arrivingTextStyle',
    'codeBlockStyle',
    'counterStyle',
    'followEndStyle',
    'soundBarsStyle',
    'swapStyle',
    'workMarkStyle',
    'confirmStyle',
    'mentionsStyle',
    'imageViewerStyle',
    'boardStyle',
  ];

  List<ComicStyle> get _all => [
    filledButtonStyle,
    buttonStyle,
    textButtonStyle,
    iconButtonStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    textFieldStyle,
    chipStyle,
    sliderStyle,
    segmentedButtonStyle,
    cardStyle,
    dialogStyle,
    sheetStyle,
    menuStyle,
    snackBarStyle,
    tooltipStyle,
    badgeStyle,
    avatarStyle,
    optionStyle,
    stepperStyle,
    datePickerStyle,
    timePickerStyle,
    listTileStyle,
    listSectionStyle,
    tableStyle,
    treeStyle,
    appBarStyle,
    navigationBarStyle,
    navigationRailStyle,
    navigationDrawerStyle,
    tabBarStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    bannerStyle,
    toastStyle,
    popoverStyle,
    progressStyle,
    meterStyle,
    disclosureStyle,
    sectionHeaderStyle,
    tagStyle,
    dividerStyle,
    timelineStyle,
    chartStyle,
    panelStyle,
    captionStyle,
    balloonStyle,
    burstStyle,
    emptyStateStyle,
    scaffoldStyle,
    scrollAreaStyle,
    splitButtonStyle,
    fileUploadStyle,
    ratingStyle,
    animatedRowsStyle,
    arrivingTextStyle,
    codeBlockStyle,
    counterStyle,
    followEndStyle,
    soundBarsStyle,
    swapStyle,
    workMarkStyle,
    confirmStyle,
    mentionsStyle,
    imageViewerStyle,
    boardStyle,
  ];

  static ComicComponentThemes _of(List<ComicStyle> s) => ComicComponentThemes(
    filledButtonStyle: s[0],
    buttonStyle: s[1],
    textButtonStyle: s[2],
    iconButtonStyle: s[3],
    checkboxStyle: s[4],
    radioStyle: s[5],
    switchStyle: s[6],
    textFieldStyle: s[7],
    chipStyle: s[8],
    sliderStyle: s[9],
    segmentedButtonStyle: s[10],
    cardStyle: s[11],
    dialogStyle: s[12],
    sheetStyle: s[13],
    menuStyle: s[14],
    snackBarStyle: s[15],
    tooltipStyle: s[16],
    badgeStyle: s[17],
    avatarStyle: s[18],
    optionStyle: s[19],
    stepperStyle: s[20],
    datePickerStyle: s[21],
    timePickerStyle: s[22],
    listTileStyle: s[23],
    listSectionStyle: s[24],
    tableStyle: s[25],
    treeStyle: s[26],
    appBarStyle: s[27],
    navigationBarStyle: s[28],
    navigationRailStyle: s[29],
    navigationDrawerStyle: s[30],
    tabBarStyle: s[31],
    breadcrumbStyle: s[32],
    paginationStyle: s[33],
    stepProgressStyle: s[34],
    bannerStyle: s[35],
    toastStyle: s[36],
    popoverStyle: s[37],
    progressStyle: s[38],
    meterStyle: s[39],
    disclosureStyle: s[40],
    sectionHeaderStyle: s[41],
    tagStyle: s[42],
    dividerStyle: s[43],
    timelineStyle: s[44],
    chartStyle: s[45],
    panelStyle: s[46],
    captionStyle: s[47],
    balloonStyle: s[48],
    burstStyle: s[49],
    emptyStateStyle: s[50],
    scaffoldStyle: s[51],
    scrollAreaStyle: s[52],
    splitButtonStyle: s[53],
    fileUploadStyle: s[54],
    ratingStyle: s[55],
    animatedRowsStyle: s[56],
    arrivingTextStyle: s[57],
    codeBlockStyle: s[58],
    counterStyle: s[59],
    followEndStyle: s[60],
    soundBarsStyle: s[61],
    swapStyle: s[62],
    workMarkStyle: s[63],
    confirmStyle: s[64],
    mentionsStyle: s[65],
    imageViewerStyle: s[66],
    boardStyle: s[67],
  );

  /// A copy with the given styles replaced.
  ComicComponentThemes copyWith({
    ComicStyle? filledButtonStyle,
    ComicStyle? buttonStyle,
    ComicStyle? textButtonStyle,
    ComicStyle? iconButtonStyle,
    ComicStyle? checkboxStyle,
    ComicStyle? radioStyle,
    ComicStyle? switchStyle,
    ComicStyle? textFieldStyle,
    ComicStyle? chipStyle,
    ComicStyle? sliderStyle,
    ComicStyle? segmentedButtonStyle,
    ComicStyle? cardStyle,
    ComicStyle? dialogStyle,
    ComicStyle? sheetStyle,
    ComicStyle? menuStyle,
    ComicStyle? snackBarStyle,
    ComicStyle? tooltipStyle,
    ComicStyle? badgeStyle,
    ComicStyle? avatarStyle,
    ComicStyle? optionStyle,
    ComicStyle? stepperStyle,
    ComicStyle? datePickerStyle,
    ComicStyle? timePickerStyle,
    ComicStyle? listTileStyle,
    ComicStyle? listSectionStyle,
    ComicStyle? tableStyle,
    ComicStyle? treeStyle,
    ComicStyle? appBarStyle,
    ComicStyle? navigationBarStyle,
    ComicStyle? navigationRailStyle,
    ComicStyle? navigationDrawerStyle,
    ComicStyle? tabBarStyle,
    ComicStyle? breadcrumbStyle,
    ComicStyle? paginationStyle,
    ComicStyle? stepProgressStyle,
    ComicStyle? bannerStyle,
    ComicStyle? toastStyle,
    ComicStyle? popoverStyle,
    ComicStyle? progressStyle,
    ComicStyle? meterStyle,
    ComicStyle? disclosureStyle,
    ComicStyle? sectionHeaderStyle,
    ComicStyle? tagStyle,
    ComicStyle? dividerStyle,
    ComicStyle? timelineStyle,
    ComicStyle? chartStyle,
    ComicStyle? panelStyle,
    ComicStyle? captionStyle,
    ComicStyle? balloonStyle,
    ComicStyle? burstStyle,
    ComicStyle? emptyStateStyle,
    ComicStyle? scaffoldStyle,
    ComicStyle? scrollAreaStyle,
    ComicStyle? splitButtonStyle,
    ComicStyle? fileUploadStyle,
    ComicStyle? ratingStyle,
    ComicStyle? animatedRowsStyle,
    ComicStyle? arrivingTextStyle,
    ComicStyle? codeBlockStyle,
    ComicStyle? counterStyle,
    ComicStyle? followEndStyle,
    ComicStyle? soundBarsStyle,
    ComicStyle? swapStyle,
    ComicStyle? workMarkStyle,
    ComicStyle? confirmStyle,
    ComicStyle? mentionsStyle,
    ComicStyle? imageViewerStyle,
    ComicStyle? boardStyle,
  }) => ComicComponentThemes(
    filledButtonStyle: filledButtonStyle ?? this.filledButtonStyle,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    textButtonStyle: textButtonStyle ?? this.textButtonStyle,
    iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    chipStyle: chipStyle ?? this.chipStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    segmentedButtonStyle: segmentedButtonStyle ?? this.segmentedButtonStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    snackBarStyle: snackBarStyle ?? this.snackBarStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    optionStyle: optionStyle ?? this.optionStyle,
    stepperStyle: stepperStyle ?? this.stepperStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    timePickerStyle: timePickerStyle ?? this.timePickerStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    listSectionStyle: listSectionStyle ?? this.listSectionStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    navigationBarStyle: navigationBarStyle ?? this.navigationBarStyle,
    navigationRailStyle: navigationRailStyle ?? this.navigationRailStyle,
    navigationDrawerStyle: navigationDrawerStyle ?? this.navigationDrawerStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    panelStyle: panelStyle ?? this.panelStyle,
    captionStyle: captionStyle ?? this.captionStyle,
    balloonStyle: balloonStyle ?? this.balloonStyle,
    burstStyle: burstStyle ?? this.burstStyle,
    emptyStateStyle: emptyStateStyle ?? this.emptyStateStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    mentionsStyle: mentionsStyle ?? this.mentionsStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
    boardStyle: boardStyle ?? this.boardStyle,
  );

  /// These styles with [other]'s merged over them ([RawStyle.merge]); where
  /// both set a property, [other]'s wins.
  ComicComponentThemes merge(ComicComponentThemes? other) {
    if (other == null) return this;
    final x = _all, y = other._all;
    return _of([for (var i = 0; i < x.length; i++) y[i].merge(x[i])]);
  }

  /// Between [a] and [b] at [t].
  static ComicComponentThemes lerp(
    ComicComponentThemes a,
    ComicComponentThemes b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    final x = a._all, y = b._all;
    return _of([
      for (var i = 0; i < x.length; i++) ComicStyle.lerp(x[i], y[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ComicComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < _names.length; i++) {
      properties.add(
        DiagnosticsProperty<ComicStyle>(
          _names[i],
          all[i],
          defaultValue: const ComicStyle(),
        ),
      );
    }
  }
}

/// The states for a style, from a control's own flags.
Set<WidgetState> comicStates({
  bool enabled = true,
  bool hovered = false,
  bool focused = false,
  bool pressed = false,
  bool selected = false,
  bool error = false,
}) => {
  if (!enabled) WidgetState.disabled,
  if (hovered) WidgetState.hovered,
  if (focused) WidgetState.focused,
  if (pressed) WidgetState.pressed,
  if (selected) WidgetState.selected,
  if (error) WidgetState.error,
};
