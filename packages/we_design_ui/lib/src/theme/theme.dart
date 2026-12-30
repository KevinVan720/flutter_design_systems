import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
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
import 'on_fill.dart';
import 'shape.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// WeUI's theme: its colours, its type, its corners, and one look for each
/// kind of part.
///
/// ```dart
/// WeApp(
///   theme: WeThemeData.light(
///     accent: const Color(0xFF0A7CFF),
///     // Buttons with small corners, and nothing else.
///     buttonStyle: const WeStyle(
///       borderRadius: WidgetStatePropertyAll(
///         BorderRadius.all(Radius.circular(6)),
///       ),
///     ),
///   ),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class WeThemeData with Diagnosticable {
  /// Every value given.
  WeThemeData({
    required this.colors,
    required this.textTheme,
    this.corners = const WeCorners(),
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
    this.toggleGroupStyle,
    this.toolbarStyle,
    this.appBarStyle,
    this.paginationStyle,
    this.pageDotsStyle,
    this.stepProgressStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.sheetStyle,
    this.bannerStyle,
    this.commandPaletteStyle,
    this.calendarStyle,
    this.pickerStyle,
    this.ratingStyle,
    this.fileUploadStyle,
    this.disclosureStyle,
    this.listGroupStyle,
    this.sectionHeaderStyle,
    this.badgeStyle,
    this.tagStyle,
    this.mediaStyle,
    this.descriptionListStyle,
    this.timelineStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.treeStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.refreshIndicatorStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.carouselStyle,
    this.chatBubbleStyle,
    this.statusViewStyle,
    this.skeletonStyle,
    this.meterStyle,
    this.chartStyle,
    this.statStyle,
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
  }) : glyphs = glyphs ?? weGlyphs;

  static WeColors _colors(WeColors colors, Color? accent) =>
      accent == null ? colors : colors.withAccent(accent);

  /// The dark look. [accent] is a colour in place of the green, [typeface] and
  /// [codeTypeface] are the app's own in place of the system's, and [care] is
  /// WeUI's care mode, which readers who ask their system for more contrast get
  /// in any case.
  factory WeThemeData.dark({
    Color? accent,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    bool care = false,
    WeCorners corners = const WeCorners(),
    RawGlyphs? glyphs,
    WeStyle? buttonStyle,
    WeStyle? iconButtonStyle,
    WeStyle? textFieldStyle,
    WeStyle? checkboxStyle,
    WeStyle? radioStyle,
    WeStyle? switchStyle,
    WeStyle? sliderStyle,
    WeStyle? selectStyle,
    WeStyle? menuStyle,
    WeStyle? tabStyle,
    WeStyle? segmentedStyle,
    WeStyle? chipStyle,
    WeStyle? cardStyle,
    WeStyle? listTileStyle,
    WeStyle? dialogStyle,
    WeStyle? toastStyle,
    WeStyle? progressStyle,
    WeStyle? navigationStyle,
    WeStyle? avatarStyle,
    WeStyle? floatingActionButtonStyle,
    WeStyle? linkStyle,
    WeStyle? toggleGroupStyle,
    WeStyle? toolbarStyle,
    WeStyle? appBarStyle,
    WeStyle? paginationStyle,
    WeStyle? pageDotsStyle,
    WeStyle? stepProgressStyle,
    WeStyle? tooltipStyle,
    WeStyle? popoverStyle,
    WeStyle? sheetStyle,
    WeStyle? bannerStyle,
    WeStyle? commandPaletteStyle,
    WeStyle? calendarStyle,
    WeStyle? pickerStyle,
    WeStyle? ratingStyle,
    WeStyle? fileUploadStyle,
    WeStyle? disclosureStyle,
    WeStyle? listGroupStyle,
    WeStyle? sectionHeaderStyle,
    WeStyle? badgeStyle,
    WeStyle? tagStyle,
    WeStyle? mediaStyle,
    WeStyle? descriptionListStyle,
    WeStyle? timelineStyle,
    WeStyle? tableStyle,
    WeStyle? dataTableStyle,
    WeStyle? treeStyle,
    WeStyle? reorderableListStyle,
    WeStyle? swipeActionsStyle,
    WeStyle? refreshIndicatorStyle,
    WeStyle? scrollAreaStyle,
    WeStyle? splitViewStyle,
    WeStyle? carouselStyle,
    WeStyle? chatBubbleStyle,
    WeStyle? statusViewStyle,
    WeStyle? skeletonStyle,
    WeStyle? meterStyle,
    WeStyle? chartStyle,
    WeStyle? statStyle,
    WeStyle? swapStyle,
    WeStyle? animatedRowsStyle,
    WeStyle? counterStyle,
    WeStyle? arrivingTextStyle,
    WeStyle? followEndStyle,
    WeStyle? workMarkStyle,
    WeStyle? codeBlockStyle,
    WeStyle? soundBarsStyle,
    WeStyle? confirmStyle,
    WeStyle? mentionsStyle,
    WeStyle? imageViewerStyle,
    WeStyle? boardStyle,
  }) => WeThemeData(
    colors: _colors(care ? WeColors.careDark : WeColors.dark, accent),
    textTheme: WeTextTheme.from(
      care ? WeColors.careDark : WeColors.dark,
      typeface: typeface ?? WeTextTheme.systemTypeface,
      codeTypeface: codeTypeface ?? WeTextTheme.systemTypeface,
    ),
    corners: corners,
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
    toggleGroupStyle: toggleGroupStyle,
    toolbarStyle: toolbarStyle,
    appBarStyle: appBarStyle,
    paginationStyle: paginationStyle,
    pageDotsStyle: pageDotsStyle,
    stepProgressStyle: stepProgressStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    sheetStyle: sheetStyle,
    bannerStyle: bannerStyle,
    commandPaletteStyle: commandPaletteStyle,
    calendarStyle: calendarStyle,
    pickerStyle: pickerStyle,
    ratingStyle: ratingStyle,
    fileUploadStyle: fileUploadStyle,
    disclosureStyle: disclosureStyle,
    listGroupStyle: listGroupStyle,
    sectionHeaderStyle: sectionHeaderStyle,
    badgeStyle: badgeStyle,
    tagStyle: tagStyle,
    mediaStyle: mediaStyle,
    descriptionListStyle: descriptionListStyle,
    timelineStyle: timelineStyle,
    tableStyle: tableStyle,
    dataTableStyle: dataTableStyle,
    treeStyle: treeStyle,
    reorderableListStyle: reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle,
    refreshIndicatorStyle: refreshIndicatorStyle,
    scrollAreaStyle: scrollAreaStyle,
    splitViewStyle: splitViewStyle,
    carouselStyle: carouselStyle,
    chatBubbleStyle: chatBubbleStyle,
    statusViewStyle: statusViewStyle,
    skeletonStyle: skeletonStyle,
    meterStyle: meterStyle,
    chartStyle: chartStyle,
    statStyle: statStyle,
    swapStyle: swapStyle,
    animatedRowsStyle: animatedRowsStyle,
    counterStyle: counterStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    confirmStyle: confirmStyle,
    mentionsStyle: mentionsStyle,
    imageViewerStyle: imageViewerStyle,
    boardStyle: boardStyle,
  );

  /// The light look, with the same values to give as [WeThemeData.dark].
  factory WeThemeData.light({
    Color? accent,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    bool care = false,
    WeCorners corners = const WeCorners(),
    RawGlyphs? glyphs,
    WeStyle? buttonStyle,
    WeStyle? iconButtonStyle,
    WeStyle? textFieldStyle,
    WeStyle? checkboxStyle,
    WeStyle? radioStyle,
    WeStyle? switchStyle,
    WeStyle? sliderStyle,
    WeStyle? selectStyle,
    WeStyle? menuStyle,
    WeStyle? tabStyle,
    WeStyle? segmentedStyle,
    WeStyle? chipStyle,
    WeStyle? cardStyle,
    WeStyle? listTileStyle,
    WeStyle? dialogStyle,
    WeStyle? toastStyle,
    WeStyle? progressStyle,
    WeStyle? navigationStyle,
    WeStyle? avatarStyle,
    WeStyle? floatingActionButtonStyle,
    WeStyle? linkStyle,
    WeStyle? toggleGroupStyle,
    WeStyle? toolbarStyle,
    WeStyle? appBarStyle,
    WeStyle? paginationStyle,
    WeStyle? pageDotsStyle,
    WeStyle? stepProgressStyle,
    WeStyle? tooltipStyle,
    WeStyle? popoverStyle,
    WeStyle? sheetStyle,
    WeStyle? bannerStyle,
    WeStyle? commandPaletteStyle,
    WeStyle? calendarStyle,
    WeStyle? pickerStyle,
    WeStyle? ratingStyle,
    WeStyle? fileUploadStyle,
    WeStyle? disclosureStyle,
    WeStyle? listGroupStyle,
    WeStyle? sectionHeaderStyle,
    WeStyle? badgeStyle,
    WeStyle? tagStyle,
    WeStyle? mediaStyle,
    WeStyle? descriptionListStyle,
    WeStyle? timelineStyle,
    WeStyle? tableStyle,
    WeStyle? dataTableStyle,
    WeStyle? treeStyle,
    WeStyle? reorderableListStyle,
    WeStyle? swipeActionsStyle,
    WeStyle? refreshIndicatorStyle,
    WeStyle? scrollAreaStyle,
    WeStyle? splitViewStyle,
    WeStyle? carouselStyle,
    WeStyle? chatBubbleStyle,
    WeStyle? statusViewStyle,
    WeStyle? skeletonStyle,
    WeStyle? meterStyle,
    WeStyle? chartStyle,
    WeStyle? statStyle,
    WeStyle? swapStyle,
    WeStyle? animatedRowsStyle,
    WeStyle? counterStyle,
    WeStyle? arrivingTextStyle,
    WeStyle? followEndStyle,
    WeStyle? workMarkStyle,
    WeStyle? codeBlockStyle,
    WeStyle? soundBarsStyle,
    WeStyle? confirmStyle,
    WeStyle? mentionsStyle,
    WeStyle? imageViewerStyle,
    WeStyle? boardStyle,
  }) => WeThemeData(
    colors: _colors(care ? WeColors.careLight : WeColors.light, accent),
    textTheme: WeTextTheme.from(
      care ? WeColors.careLight : WeColors.light,
      typeface: typeface ?? WeTextTheme.systemTypeface,
      codeTypeface: codeTypeface ?? WeTextTheme.systemTypeface,
    ),
    corners: corners,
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
    toggleGroupStyle: toggleGroupStyle,
    toolbarStyle: toolbarStyle,
    appBarStyle: appBarStyle,
    paginationStyle: paginationStyle,
    pageDotsStyle: pageDotsStyle,
    stepProgressStyle: stepProgressStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    sheetStyle: sheetStyle,
    bannerStyle: bannerStyle,
    commandPaletteStyle: commandPaletteStyle,
    calendarStyle: calendarStyle,
    pickerStyle: pickerStyle,
    ratingStyle: ratingStyle,
    fileUploadStyle: fileUploadStyle,
    disclosureStyle: disclosureStyle,
    listGroupStyle: listGroupStyle,
    sectionHeaderStyle: sectionHeaderStyle,
    badgeStyle: badgeStyle,
    tagStyle: tagStyle,
    mediaStyle: mediaStyle,
    descriptionListStyle: descriptionListStyle,
    timelineStyle: timelineStyle,
    tableStyle: tableStyle,
    dataTableStyle: dataTableStyle,
    treeStyle: treeStyle,
    reorderableListStyle: reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle,
    refreshIndicatorStyle: refreshIndicatorStyle,
    scrollAreaStyle: scrollAreaStyle,
    splitViewStyle: splitViewStyle,
    carouselStyle: carouselStyle,
    chatBubbleStyle: chatBubbleStyle,
    statusViewStyle: statusViewStyle,
    skeletonStyle: skeletonStyle,
    meterStyle: meterStyle,
    chartStyle: chartStyle,
    statStyle: statStyle,
    swapStyle: swapStyle,
    animatedRowsStyle: animatedRowsStyle,
    counterStyle: counterStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    confirmStyle: confirmStyle,
    mentionsStyle: mentionsStyle,
    imageViewerStyle: imageViewerStyle,
    boardStyle: boardStyle,
  );

  /// The colours.
  final WeColors colors;

  /// The type.
  final WeTextTheme textTheme;

  /// The corners of the parts.
  final WeCorners corners;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [WeButton]'s look.
  final WeStyle? buttonStyle;

  /// Every [WeIconButton]'s look.
  final WeStyle? iconButtonStyle;

  /// Every [WeTextField]'s look.
  final WeStyle? textFieldStyle;

  /// Every [WeCheckbox]'s look.
  final WeStyle? checkboxStyle;

  /// Every [WeRadio]'s look.
  final WeStyle? radioStyle;

  /// Every [WeSwitch]'s look.
  final WeStyle? switchStyle;

  /// Every [WeSlider]'s look.
  final WeStyle? sliderStyle;

  /// Every [WeSelect]'s field.
  final WeStyle? selectStyle;

  /// Every menu's look: a [WeMenu]'s and a [WeSelect]'s.
  final WeStyle? menuStyle;

  /// Every [WeTabBar]'s look.
  final WeStyle? tabStyle;

  /// Every [WeSegmentedButton]'s look.
  final WeStyle? segmentedStyle;

  /// Every [WeChip]'s look.
  final WeStyle? chipStyle;

  /// Every [WeCard]'s look.
  final WeStyle? cardStyle;

  /// Every [WeListTile]'s look.
  final WeStyle? listTileStyle;

  /// Every [WeDialog]'s look.
  final WeStyle? dialogStyle;

  /// Every toast's look.
  final WeStyle? toastStyle;

  /// Every [WeProgressBar]'s and [WeSpinner]'s look.
  final WeStyle? progressStyle;

  /// Every [WeScaffold]'s places.
  final WeStyle? navigationStyle;

  /// Every [WeAvatar]'s look.
  final WeStyle? avatarStyle;

  /// How every [WeSwap] moves: its [RawStyle.motion].
  final WeStyle? swapStyle;

  /// How the rows of every [WeAnimatedRows] move: its [RawStyle.motion].
  final WeStyle? animatedRowsStyle;

  /// How the digits of every [WeCounter] move: its [RawStyle.motion].
  final WeStyle? counterStyle;

  /// Every [WeArrivingText]'s look.
  final WeStyle? arrivingTextStyle;

  /// The look of every [WeFollowEnd]'s button.
  final WeStyle? followEndStyle;

  /// Every [WeTaskMark]'s look.
  final WeStyle? workMarkStyle;

  /// Every [WeCodeBlock]'s look.
  final WeStyle? codeBlockStyle;

  /// Every [WeSoundBars]' look.
  final WeStyle? soundBarsStyle;

  /// Every [WeSlideToConfirm]'s and [WeHoldToConfirm]'s look.
  final WeStyle? confirmStyle;

  /// The list of every [WeMentions], over [menuStyle].
  final WeStyle? mentionsStyle;

  /// The buttons of every image viewer ([showWeImageViewer]).
  final WeStyle? imageViewerStyle;

  /// The cards of every [WeBoard].
  final WeStyle? boardStyle;

  /// Every [WeDisclosure]'s and [WeAccordion]'s look.
  final WeStyle? disclosureStyle;

  /// Every [WeListGroup]'s look.
  final WeStyle? listGroupStyle;

  /// Every [WeSectionHeader]'s words.
  final WeStyle? sectionHeaderStyle;

  /// Every [WeBadge]'s look.
  final WeStyle? badgeStyle;

  /// Every [WeTag]'s look.
  final WeStyle? tagStyle;

  /// Every [WeMedia]'s frame.
  final WeStyle? mediaStyle;

  /// Every [WeDescriptionList]'s words.
  final WeStyle? descriptionListStyle;

  /// Every [WeTimeline]'s look.
  final WeStyle? timelineStyle;

  /// Every [WeTable]'s look.
  final WeStyle? tableStyle;

  /// Every [WeDataTable]'s look.
  final WeStyle? dataTableStyle;

  /// Every [WeTree]'s rows.
  final WeStyle? treeStyle;

  /// Every [WeReorderableList]'s look.
  final WeStyle? reorderableListStyle;

  /// Every [WeSwipeActions]' look.
  final WeStyle? swipeActionsStyle;

  /// Every [WeRefreshIndicator]'s look.
  final WeStyle? refreshIndicatorStyle;

  /// Every [WeScrollArea]'s bar.
  final WeStyle? scrollAreaStyle;

  /// Every [WeSplitView]'s divider.
  final WeStyle? splitViewStyle;

  /// Every [WeCarousel]'s look.
  final WeStyle? carouselStyle;

  /// Every [WeBubble]'s look.
  final WeStyle? chatBubbleStyle;

  /// Every [WeStatusView]'s look.
  final WeStyle? statusViewStyle;

  /// Every [WeSkeleton]'s look.
  final WeStyle? skeletonStyle;

  /// Every [WeMeter]'s look.
  final WeStyle? meterStyle;

  /// Every chart's look, and a [WeGauge]'s, a [WeHeatmap]'s and
  /// a [WeSparkline]'s.
  final WeStyle? chartStyle;

  /// Every [WeStat]'s look.
  final WeStyle? statStyle;

  /// Every [WeFloatingActionButton]'s look.
  final WeStyle? floatingActionButtonStyle;

  /// Every [WeLink]'s and [WeBreadcrumb]'s words.
  final WeStyle? linkStyle;

  /// Every [WeToggleGroup]'s look.
  final WeStyle? toggleGroupStyle;

  /// Every [WeToolbar]'s bar.
  final WeStyle? toolbarStyle;

  /// Every [WeAppBar]'s bar.
  final WeStyle? appBarStyle;

  /// Every [WePagination]'s look.
  final WeStyle? paginationStyle;

  /// Every [WePageDots]' look.
  final WeStyle? pageDotsStyle;

  /// Every [WeStepProgress]' look.
  final WeStyle? stepProgressStyle;

  /// Every [WeTooltip]'s look.
  final WeStyle? tooltipStyle;

  /// Every [WePopover]'s, [WeHoverCard]'s and [WeTour]'s
  /// card.
  final WeStyle? popoverStyle;

  /// Every sheet's look: a [WeSheet]'s, a [WeSideSheet]'s and an
  /// [WeActionSheet]'s.
  final WeStyle? sheetStyle;

  /// Every [WeBanner]'s look.
  final WeStyle? bannerStyle;

  /// Every [WeCommandPalette]'s look.
  final WeStyle? commandPaletteStyle;

  /// Every [WeCalendar]'s look, in the date pickers too.
  final WeStyle? calendarStyle;

  /// Every [WeRulerPicker]'s, [WeDialPicker]'s and
  /// [WeWheelPicker]'s look.
  final WeStyle? pickerStyle;

  /// Every [WeRating]'s look.
  final WeStyle? ratingStyle;

  /// Every [WeFileUpload]'s look.
  final WeStyle? fileUploadStyle;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// A copy with the values given changed. New [colors] with no [textTheme]
  /// recolour the text and keep its sizes, weights and typeface.
  WeThemeData copyWith({
    WeColors? colors,
    WeTextTheme? textTheme,
    WeCorners? corners,
    RawGlyphs? glyphs,
    WeStyle? buttonStyle,
    WeStyle? iconButtonStyle,
    WeStyle? textFieldStyle,
    WeStyle? checkboxStyle,
    WeStyle? radioStyle,
    WeStyle? switchStyle,
    WeStyle? sliderStyle,
    WeStyle? selectStyle,
    WeStyle? menuStyle,
    WeStyle? tabStyle,
    WeStyle? segmentedStyle,
    WeStyle? chipStyle,
    WeStyle? cardStyle,
    WeStyle? listTileStyle,
    WeStyle? dialogStyle,
    WeStyle? toastStyle,
    WeStyle? progressStyle,
    WeStyle? navigationStyle,
    WeStyle? avatarStyle,
    WeStyle? floatingActionButtonStyle,
    WeStyle? linkStyle,
    WeStyle? toggleGroupStyle,
    WeStyle? toolbarStyle,
    WeStyle? appBarStyle,
    WeStyle? paginationStyle,
    WeStyle? pageDotsStyle,
    WeStyle? stepProgressStyle,
    WeStyle? tooltipStyle,
    WeStyle? popoverStyle,
    WeStyle? sheetStyle,
    WeStyle? bannerStyle,
    WeStyle? commandPaletteStyle,
    WeStyle? calendarStyle,
    WeStyle? pickerStyle,
    WeStyle? ratingStyle,
    WeStyle? fileUploadStyle,
    WeStyle? disclosureStyle,
    WeStyle? listGroupStyle,
    WeStyle? sectionHeaderStyle,
    WeStyle? badgeStyle,
    WeStyle? tagStyle,
    WeStyle? mediaStyle,
    WeStyle? descriptionListStyle,
    WeStyle? timelineStyle,
    WeStyle? tableStyle,
    WeStyle? dataTableStyle,
    WeStyle? treeStyle,
    WeStyle? reorderableListStyle,
    WeStyle? swipeActionsStyle,
    WeStyle? refreshIndicatorStyle,
    WeStyle? scrollAreaStyle,
    WeStyle? splitViewStyle,
    WeStyle? carouselStyle,
    WeStyle? chatBubbleStyle,
    WeStyle? statusViewStyle,
    WeStyle? skeletonStyle,
    WeStyle? meterStyle,
    WeStyle? chartStyle,
    WeStyle? statStyle,
    WeStyle? swapStyle,
    WeStyle? animatedRowsStyle,
    WeStyle? counterStyle,
    WeStyle? arrivingTextStyle,
    WeStyle? followEndStyle,
    WeStyle? workMarkStyle,
    WeStyle? codeBlockStyle,
    WeStyle? soundBarsStyle,
    WeStyle? confirmStyle,
    WeStyle? mentionsStyle,
    WeStyle? imageViewerStyle,
    WeStyle? boardStyle,
  }) => WeThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : weRecolored(this.textTheme, this.colors, colors)),
    corners: corners ?? this.corners,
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
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    listGroupStyle: listGroupStyle ?? this.listGroupStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    statStyle: statStyle ?? this.statStyle,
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
    floatingActionButtonStyle:
        floatingActionButtonStyle ?? this.floatingActionButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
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

  /// Between [a] and [b] by [t]: colours, type, corners and the parts' styles blend; the
  /// rest switches at the middle.
  static WeThemeData lerp(WeThemeData a, WeThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    WeStyle? s(WeStyle? x, WeStyle? y) => RawStyle.lerp(x, y, t);
    return WeThemeData(
      colors: WeColors.lerp(a.colors, b.colors, t),
      textTheme: WeTextTheme.lerp(a.textTheme, b.textTheme, t),
      corners: WeCorners.lerp(a.corners, b.corners, t),
      glyphs: near.glyphs,
      buttonStyle: s(a.buttonStyle, b.buttonStyle),
      iconButtonStyle: s(a.iconButtonStyle, b.iconButtonStyle),
      textFieldStyle: s(a.textFieldStyle, b.textFieldStyle),
      checkboxStyle: s(a.checkboxStyle, b.checkboxStyle),
      radioStyle: s(a.radioStyle, b.radioStyle),
      switchStyle: s(a.switchStyle, b.switchStyle),
      sliderStyle: s(a.sliderStyle, b.sliderStyle),
      selectStyle: s(a.selectStyle, b.selectStyle),
      menuStyle: s(a.menuStyle, b.menuStyle),
      tabStyle: s(a.tabStyle, b.tabStyle),
      segmentedStyle: s(a.segmentedStyle, b.segmentedStyle),
      chipStyle: s(a.chipStyle, b.chipStyle),
      cardStyle: s(a.cardStyle, b.cardStyle),
      listTileStyle: s(a.listTileStyle, b.listTileStyle),
      dialogStyle: s(a.dialogStyle, b.dialogStyle),
      toastStyle: s(a.toastStyle, b.toastStyle),
      progressStyle: s(a.progressStyle, b.progressStyle),
      navigationStyle: s(a.navigationStyle, b.navigationStyle),
      avatarStyle: s(a.avatarStyle, b.avatarStyle),
      floatingActionButtonStyle: s(
        a.floatingActionButtonStyle,
        b.floatingActionButtonStyle,
      ),
      linkStyle: s(a.linkStyle, b.linkStyle),
      toggleGroupStyle: s(a.toggleGroupStyle, b.toggleGroupStyle),
      toolbarStyle: s(a.toolbarStyle, b.toolbarStyle),
      appBarStyle: s(a.appBarStyle, b.appBarStyle),
      paginationStyle: s(a.paginationStyle, b.paginationStyle),
      pageDotsStyle: s(a.pageDotsStyle, b.pageDotsStyle),
      stepProgressStyle: s(a.stepProgressStyle, b.stepProgressStyle),
      tooltipStyle: s(a.tooltipStyle, b.tooltipStyle),
      popoverStyle: s(a.popoverStyle, b.popoverStyle),
      sheetStyle: s(a.sheetStyle, b.sheetStyle),
      bannerStyle: s(a.bannerStyle, b.bannerStyle),
      commandPaletteStyle: s(a.commandPaletteStyle, b.commandPaletteStyle),
      calendarStyle: s(a.calendarStyle, b.calendarStyle),
      pickerStyle: s(a.pickerStyle, b.pickerStyle),
      ratingStyle: s(a.ratingStyle, b.ratingStyle),
      fileUploadStyle: s(a.fileUploadStyle, b.fileUploadStyle),
      disclosureStyle: s(a.disclosureStyle, b.disclosureStyle),
      listGroupStyle: s(a.listGroupStyle, b.listGroupStyle),
      sectionHeaderStyle: s(a.sectionHeaderStyle, b.sectionHeaderStyle),
      badgeStyle: s(a.badgeStyle, b.badgeStyle),
      tagStyle: s(a.tagStyle, b.tagStyle),
      mediaStyle: s(a.mediaStyle, b.mediaStyle),
      descriptionListStyle: s(a.descriptionListStyle, b.descriptionListStyle),
      timelineStyle: s(a.timelineStyle, b.timelineStyle),
      tableStyle: s(a.tableStyle, b.tableStyle),
      dataTableStyle: s(a.dataTableStyle, b.dataTableStyle),
      treeStyle: s(a.treeStyle, b.treeStyle),
      reorderableListStyle: s(a.reorderableListStyle, b.reorderableListStyle),
      swipeActionsStyle: s(a.swipeActionsStyle, b.swipeActionsStyle),
      refreshIndicatorStyle: s(
        a.refreshIndicatorStyle,
        b.refreshIndicatorStyle,
      ),
      scrollAreaStyle: s(a.scrollAreaStyle, b.scrollAreaStyle),
      splitViewStyle: s(a.splitViewStyle, b.splitViewStyle),
      carouselStyle: s(a.carouselStyle, b.carouselStyle),
      chatBubbleStyle: s(a.chatBubbleStyle, b.chatBubbleStyle),
      statusViewStyle: s(a.statusViewStyle, b.statusViewStyle),
      skeletonStyle: s(a.skeletonStyle, b.skeletonStyle),
      meterStyle: s(a.meterStyle, b.meterStyle),
      chartStyle: s(a.chartStyle, b.chartStyle),
      statStyle: s(a.statStyle, b.statStyle),
      swapStyle: s(a.swapStyle, b.swapStyle),
      animatedRowsStyle: s(a.animatedRowsStyle, b.animatedRowsStyle),
      counterStyle: s(a.counterStyle, b.counterStyle),
      arrivingTextStyle: s(a.arrivingTextStyle, b.arrivingTextStyle),
      followEndStyle: s(a.followEndStyle, b.followEndStyle),
      workMarkStyle: s(a.workMarkStyle, b.workMarkStyle),
      codeBlockStyle: s(a.codeBlockStyle, b.codeBlockStyle),
      soundBarsStyle: s(a.soundBarsStyle, b.soundBarsStyle),
      confirmStyle: s(a.confirmStyle, b.confirmStyle),
      mentionsStyle: s(a.mentionsStyle, b.mentionsStyle),
      imageViewerStyle: s(a.imageViewerStyle, b.imageViewerStyle),
      boardStyle: s(a.boardStyle, b.boardStyle),
    );
  }

  List<Object?> get _all => [
    colors,
    textTheme,
    corners,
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
    toggleGroupStyle,
    toolbarStyle,
    appBarStyle,
    paginationStyle,
    pageDotsStyle,
    stepProgressStyle,
    tooltipStyle,
    popoverStyle,
    sheetStyle,
    bannerStyle,
    commandPaletteStyle,
    calendarStyle,
    pickerStyle,
    ratingStyle,
    fileUploadStyle,
    disclosureStyle,
    listGroupStyle,
    sectionHeaderStyle,
    badgeStyle,
    tagStyle,
    mediaStyle,
    descriptionListStyle,
    timelineStyle,
    tableStyle,
    dataTableStyle,
    treeStyle,
    reorderableListStyle,
    swipeActionsStyle,
    refreshIndicatorStyle,
    scrollAreaStyle,
    splitViewStyle,
    carouselStyle,
    chatBubbleStyle,
    statusViewStyle,
    skeletonStyle,
    meterStyle,
    chartStyle,
    statStyle,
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
  ];

  @override
  bool operator ==(Object other) =>
      other is WeThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<WeColors>('colors', colors))
      ..add(DiagnosticsProperty<WeCorners>('corners', corners));
  }
}

/// Gives a subtree WeUI's theme.
///
/// {@category Theme}
class WeTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const WeTheme({super.key, required this.data, required this.child});

  /// The theme.
  final WeThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of WeUI's parts: 44 by 44 for a finger, as WeUI gives
  /// its own small buttons, and 24 by 24 for a pointer. A part drawn smaller
  /// takes a tap over that much round it. [WeTheme] declares them unless a `RawTapTargetScope` over it
  /// declares the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: WeApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final WeThemeData _fallback = WeThemeData.light();

  /// The theme above [context], or the light one when there is none.
  static WeThemeData of(BuildContext context) => maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static WeThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WeScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets care mode.
    final named = weOnPlatform(this.data, RawPlatformScope.of(context));
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? weCare(named)
        : named;
    final colors = data.colors;
    final themed = _WeScope(
      given: this.data,
      page: data,
      data: data,
      child: IconTheme(
        data: IconThemeData(
          color: colors.ink,
          size: 24,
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
    properties.add(DiagnosticsProperty<WeThemeData>('data', data));
  }
}

/// Where a route opened from [context] takes its themes: outside the part of the
/// look [context] stands in. What a part makes of the theme round it, as for words on
/// a fill, stays in the part. Not exported.
BuildContext weThemesFrom(BuildContext context) {
  var from = context;
  context.visitAncestorElements((element) {
    final scope = element.widget;
    if (scope is! _WeScope) return true;
    if (scope.ofPart) from = element;
    return scope.ofPart;
  });
  return from;
}

class _WeScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _WeScope({
    required this.given,
    required this.page,
    required this.data,
    this.ofPart = false,
    required super.child,
  });

  // As the app gave it.
  final WeThemeData given;

  // That, or its stronger form.
  final WeThemeData page;

  // The same, or what it is on a filled piece.
  final WeThemeData data;

  // Whether a part put it round what stands on it.
  final bool ofPart;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      WeTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_WeScope old) =>
      !identical(data, old.data) && data != old.data ||
      !identical(page, old.page) && page != old.page;
}

/// What stands on a piece filled with [fill] whose words are in [ink]: every
/// part in [child] takes its tones from the two. With no [fill] it is as on the
/// page. Not exported.
class WeOnFill extends StatelessWidget {
  /// [child] on a piece filled with [fill].
  const WeOnFill({
    super.key,
    required this.fill,
    required this.ink,
    required this.child,
  });

  /// The piece's colour; null for one that is not filled.
  final Color? fill;

  /// The colour of its words.
  final Color ink;

  /// What stands on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_WeScope>();
    final data = scope?.data ?? WeTheme.of(context);
    return _WeScope(
      ofPart: true,
      given: scope?.given ?? data,
      page: scope?.page ?? data,
      data: switch (fill) {
        final fill? => weOnFill(data, fill, ink),
        null => data,
      },
      child: child,
    );
  }
}

/// What floats over the page: [builder] gets the page's own theme, also where
/// it was opened from a filled piece. Not exported.
class WeOverPage extends StatelessWidget {
  /// Builds with the page's theme.
  const WeOverPage({super.key, required this.builder});

  /// What floats.
  final WidgetBuilder builder;

  /// The page's own theme at [context], for a route that is opened from there.
  static WeThemeData themeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_WeScope>()?.page ??
      WeTheme.of(context);

  @override
  Widget build(BuildContext context) {
    final page = themeOf(context);
    final scope = context.dependOnInheritedWidgetOfExactType<_WeScope>();
    return _WeScope(
      ofPart: true,
      given: scope?.given ?? page,
      page: page,
      data: page,
      child: IconTheme(
        data: IconThemeData(
          color: page.colors.ink,
          size: 24,
          applyTextScaling: true,
        ),
        child: DefaultTextStyle(
          style: page.textTheme.body,
          child: Builder(builder: builder),
        ),
      ),
    );
  }
}
