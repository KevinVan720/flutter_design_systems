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

/// Nothing's theme: its colours, its type, its corners, how large it is drawn,
/// and one look for each kind of part.
///
/// ```dart
/// NothingApp(
///   theme: NothingThemeData.light(
///     accent: const Color(0xFF0A7CFF),
///     titles: NothingTitles.plain,
///     // Buttons with small corners, and nothing else.
///     buttonStyle: const NothingStyle(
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
class NothingThemeData with Diagnosticable {
  /// Every value given.
  NothingThemeData({
    required this.colors,
    required this.textTheme,
    this.corners = const NothingCorners(),
    this.density,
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
  }) : glyphs = glyphs ?? nothingGlyphs;

  /// The dark look. [accent] is the colour of the one thing that matters,
  /// [typeface] the app's own in place of Geist, and [titles] and [figures] say
  /// what pages are named in and large figures are set in.
  factory NothingThemeData.dark({
    Color? accent,
    RawTypeface? typeface,
    NothingTitles titles = NothingTitles.slab,
    NothingFigures figures = NothingFigures.dots,
    NothingCorners corners = const NothingCorners(),
    NothingDensity? density,
    RawGlyphs? glyphs,
    NothingStyle? buttonStyle,
    NothingStyle? iconButtonStyle,
    NothingStyle? textFieldStyle,
    NothingStyle? checkboxStyle,
    NothingStyle? radioStyle,
    NothingStyle? switchStyle,
    NothingStyle? sliderStyle,
    NothingStyle? selectStyle,
    NothingStyle? menuStyle,
    NothingStyle? tabStyle,
    NothingStyle? segmentedStyle,
    NothingStyle? chipStyle,
    NothingStyle? cardStyle,
    NothingStyle? listTileStyle,
    NothingStyle? dialogStyle,
    NothingStyle? toastStyle,
    NothingStyle? progressStyle,
    NothingStyle? navigationStyle,
    NothingStyle? avatarStyle,
    NothingStyle? floatingActionButtonStyle,
    NothingStyle? linkStyle,
    NothingStyle? toggleGroupStyle,
    NothingStyle? toolbarStyle,
    NothingStyle? appBarStyle,
    NothingStyle? paginationStyle,
    NothingStyle? pageDotsStyle,
    NothingStyle? stepProgressStyle,
    NothingStyle? tooltipStyle,
    NothingStyle? popoverStyle,
    NothingStyle? sheetStyle,
    NothingStyle? bannerStyle,
    NothingStyle? commandPaletteStyle,
    NothingStyle? calendarStyle,
    NothingStyle? pickerStyle,
    NothingStyle? ratingStyle,
    NothingStyle? fileUploadStyle,
    NothingStyle? disclosureStyle,
    NothingStyle? listGroupStyle,
    NothingStyle? sectionHeaderStyle,
    NothingStyle? badgeStyle,
    NothingStyle? tagStyle,
    NothingStyle? mediaStyle,
    NothingStyle? descriptionListStyle,
    NothingStyle? timelineStyle,
    NothingStyle? tableStyle,
    NothingStyle? dataTableStyle,
    NothingStyle? treeStyle,
    NothingStyle? reorderableListStyle,
    NothingStyle? swipeActionsStyle,
    NothingStyle? refreshIndicatorStyle,
    NothingStyle? scrollAreaStyle,
    NothingStyle? splitViewStyle,
    NothingStyle? carouselStyle,
    NothingStyle? chatBubbleStyle,
    NothingStyle? statusViewStyle,
    NothingStyle? skeletonStyle,
    NothingStyle? meterStyle,
    NothingStyle? chartStyle,
    NothingStyle? statStyle,
    NothingStyle? swapStyle,
    NothingStyle? animatedRowsStyle,
    NothingStyle? counterStyle,
    NothingStyle? arrivingTextStyle,
    NothingStyle? followEndStyle,
    NothingStyle? workMarkStyle,
    NothingStyle? codeBlockStyle,
    NothingStyle? soundBarsStyle,
    NothingStyle? confirmStyle,
    NothingStyle? mentionsStyle,
    NothingStyle? imageViewerStyle,
    NothingStyle? boardStyle,
  }) => NothingThemeData(
    colors: accent == null
        ? NothingColors.dark
        : NothingColors.dark.withAccent(accent),
    textTheme: NothingTextTheme.from(
      NothingColors.dark,
      typeface: typeface,
      titles: titles,
      figures: figures,
    ),
    corners: corners,
    density: density,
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

  /// The light look, with the same values to give as [NothingThemeData.dark].
  factory NothingThemeData.light({
    Color? accent,
    RawTypeface? typeface,
    NothingTitles titles = NothingTitles.slab,
    NothingFigures figures = NothingFigures.dots,
    NothingCorners corners = const NothingCorners(),
    NothingDensity? density,
    RawGlyphs? glyphs,
    NothingStyle? buttonStyle,
    NothingStyle? iconButtonStyle,
    NothingStyle? textFieldStyle,
    NothingStyle? checkboxStyle,
    NothingStyle? radioStyle,
    NothingStyle? switchStyle,
    NothingStyle? sliderStyle,
    NothingStyle? selectStyle,
    NothingStyle? menuStyle,
    NothingStyle? tabStyle,
    NothingStyle? segmentedStyle,
    NothingStyle? chipStyle,
    NothingStyle? cardStyle,
    NothingStyle? listTileStyle,
    NothingStyle? dialogStyle,
    NothingStyle? toastStyle,
    NothingStyle? progressStyle,
    NothingStyle? navigationStyle,
    NothingStyle? avatarStyle,
    NothingStyle? floatingActionButtonStyle,
    NothingStyle? linkStyle,
    NothingStyle? toggleGroupStyle,
    NothingStyle? toolbarStyle,
    NothingStyle? appBarStyle,
    NothingStyle? paginationStyle,
    NothingStyle? pageDotsStyle,
    NothingStyle? stepProgressStyle,
    NothingStyle? tooltipStyle,
    NothingStyle? popoverStyle,
    NothingStyle? sheetStyle,
    NothingStyle? bannerStyle,
    NothingStyle? commandPaletteStyle,
    NothingStyle? calendarStyle,
    NothingStyle? pickerStyle,
    NothingStyle? ratingStyle,
    NothingStyle? fileUploadStyle,
    NothingStyle? disclosureStyle,
    NothingStyle? listGroupStyle,
    NothingStyle? sectionHeaderStyle,
    NothingStyle? badgeStyle,
    NothingStyle? tagStyle,
    NothingStyle? mediaStyle,
    NothingStyle? descriptionListStyle,
    NothingStyle? timelineStyle,
    NothingStyle? tableStyle,
    NothingStyle? dataTableStyle,
    NothingStyle? treeStyle,
    NothingStyle? reorderableListStyle,
    NothingStyle? swipeActionsStyle,
    NothingStyle? refreshIndicatorStyle,
    NothingStyle? scrollAreaStyle,
    NothingStyle? splitViewStyle,
    NothingStyle? carouselStyle,
    NothingStyle? chatBubbleStyle,
    NothingStyle? statusViewStyle,
    NothingStyle? skeletonStyle,
    NothingStyle? meterStyle,
    NothingStyle? chartStyle,
    NothingStyle? statStyle,
    NothingStyle? swapStyle,
    NothingStyle? animatedRowsStyle,
    NothingStyle? counterStyle,
    NothingStyle? arrivingTextStyle,
    NothingStyle? followEndStyle,
    NothingStyle? workMarkStyle,
    NothingStyle? codeBlockStyle,
    NothingStyle? soundBarsStyle,
    NothingStyle? confirmStyle,
    NothingStyle? mentionsStyle,
    NothingStyle? imageViewerStyle,
    NothingStyle? boardStyle,
  }) => NothingThemeData(
    colors: accent == null
        ? NothingColors.light
        : NothingColors.light.withAccent(accent),
    textTheme: NothingTextTheme.from(
      NothingColors.light,
      typeface: typeface,
      titles: titles,
      figures: figures,
    ),
    corners: corners,
    density: density,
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
  final NothingColors colors;

  /// The type.
  final NothingTextTheme textTheme;

  /// The corners of the parts.
  final NothingCorners corners;

  /// How large the parts are drawn; [NothingDensity.of] the window when null.
  final NothingDensity? density;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [NothingButton]'s look.
  final NothingStyle? buttonStyle;

  /// Every [NothingIconButton]'s look.
  final NothingStyle? iconButtonStyle;

  /// Every [NothingTextField]'s look.
  final NothingStyle? textFieldStyle;

  /// Every [NothingCheckbox]'s look.
  final NothingStyle? checkboxStyle;

  /// Every [NothingRadio]'s look.
  final NothingStyle? radioStyle;

  /// Every [NothingSwitch]'s look.
  final NothingStyle? switchStyle;

  /// Every [NothingSlider]'s look.
  final NothingStyle? sliderStyle;

  /// Every [NothingSelect]'s field.
  final NothingStyle? selectStyle;

  /// Every menu's look: a [NothingMenu]'s and a [NothingSelect]'s.
  final NothingStyle? menuStyle;

  /// Every [NothingTabBar]'s look.
  final NothingStyle? tabStyle;

  /// Every [NothingSegmentedButton]'s look.
  final NothingStyle? segmentedStyle;

  /// Every [NothingChip]'s look.
  final NothingStyle? chipStyle;

  /// Every [NothingCard]'s look.
  final NothingStyle? cardStyle;

  /// Every [NothingListTile]'s look.
  final NothingStyle? listTileStyle;

  /// Every [NothingDialog]'s look.
  final NothingStyle? dialogStyle;

  /// Every toast's look.
  final NothingStyle? toastStyle;

  /// Every [NothingProgressBar]'s and [NothingSpinner]'s look.
  final NothingStyle? progressStyle;

  /// Every [NothingScaffold]'s places.
  final NothingStyle? navigationStyle;

  /// Every [NothingAvatar]'s look.
  final NothingStyle? avatarStyle;

  /// How every [NothingSwap] moves: its [RawStyle.motion].
  final NothingStyle? swapStyle;

  /// How the rows of every [NothingAnimatedRows] move: its [RawStyle.motion].
  final NothingStyle? animatedRowsStyle;

  /// How the digits of every [NothingCounter] move: its [RawStyle.motion].
  final NothingStyle? counterStyle;

  /// Every [NothingArrivingText]'s look.
  final NothingStyle? arrivingTextStyle;

  /// The look of every [NothingFollowEnd]'s button.
  final NothingStyle? followEndStyle;

  /// Every [NothingWorkMark]'s look.
  final NothingStyle? workMarkStyle;

  /// Every [NothingCodeBlock]'s look.
  final NothingStyle? codeBlockStyle;

  /// Every [NothingSoundBars]' look.
  final NothingStyle? soundBarsStyle;

  /// Every [NothingSlideToConfirm]'s and [NothingHoldToConfirm]'s look.
  final NothingStyle? confirmStyle;

  /// The list of every [NothingMentions], over [menuStyle].
  final NothingStyle? mentionsStyle;

  /// The buttons of every image viewer ([showNothingImageViewer]).
  final NothingStyle? imageViewerStyle;

  /// The cards of every [NothingBoard].
  final NothingStyle? boardStyle;

  /// Every [NothingDisclosure]'s and [NothingAccordion]'s look.
  final NothingStyle? disclosureStyle;

  /// Every [NothingListGroup]'s look.
  final NothingStyle? listGroupStyle;

  /// Every [NothingSectionHeader]'s words.
  final NothingStyle? sectionHeaderStyle;

  /// Every [NothingBadge]'s look.
  final NothingStyle? badgeStyle;

  /// Every [NothingTag]'s look.
  final NothingStyle? tagStyle;

  /// Every [NothingMedia]'s frame.
  final NothingStyle? mediaStyle;

  /// Every [NothingDescriptionList]'s words.
  final NothingStyle? descriptionListStyle;

  /// Every [NothingTimeline]'s look.
  final NothingStyle? timelineStyle;

  /// Every [NothingTable]'s look.
  final NothingStyle? tableStyle;

  /// Every [NothingDataTable]'s look.
  final NothingStyle? dataTableStyle;

  /// Every [NothingTree]'s rows.
  final NothingStyle? treeStyle;

  /// Every [NothingReorderableList]'s look.
  final NothingStyle? reorderableListStyle;

  /// Every [NothingSwipeActions]' look.
  final NothingStyle? swipeActionsStyle;

  /// Every [NothingRefreshIndicator]'s look.
  final NothingStyle? refreshIndicatorStyle;

  /// Every [NothingScrollArea]'s bar.
  final NothingStyle? scrollAreaStyle;

  /// Every [NothingSplitView]'s divider.
  final NothingStyle? splitViewStyle;

  /// Every [NothingCarousel]'s look.
  final NothingStyle? carouselStyle;

  /// Every [NothingChatBubble]'s look.
  final NothingStyle? chatBubbleStyle;

  /// Every [NothingStatusView]'s look.
  final NothingStyle? statusViewStyle;

  /// Every [NothingSkeleton]'s look.
  final NothingStyle? skeletonStyle;

  /// Every [NothingMeter]'s look.
  final NothingStyle? meterStyle;

  /// Every chart's look, and a [NothingGauge]'s, a [NothingHeatmap]'s and
  /// a [NothingSparkline]'s.
  final NothingStyle? chartStyle;

  /// Every [NothingStat]'s look.
  final NothingStyle? statStyle;

  /// Every [NothingFloatingActionButton]'s look.
  final NothingStyle? floatingActionButtonStyle;

  /// Every [NothingLink]'s and [NothingBreadcrumb]'s words.
  final NothingStyle? linkStyle;

  /// Every [NothingToggleGroup]'s look.
  final NothingStyle? toggleGroupStyle;

  /// Every [NothingToolbar]'s bar.
  final NothingStyle? toolbarStyle;

  /// Every [NothingAppBar]'s bar.
  final NothingStyle? appBarStyle;

  /// Every [NothingPagination]'s look.
  final NothingStyle? paginationStyle;

  /// Every [NothingPageDots]' look.
  final NothingStyle? pageDotsStyle;

  /// Every [NothingStepProgress]' look.
  final NothingStyle? stepProgressStyle;

  /// Every [NothingTooltip]'s look.
  final NothingStyle? tooltipStyle;

  /// Every [NothingPopover]'s, [NothingHoverCard]'s and [NothingTour]'s
  /// card.
  final NothingStyle? popoverStyle;

  /// Every sheet's look: a [NothingSheet]'s, a [NothingSideSheet]'s and an
  /// [NothingActionSheet]'s.
  final NothingStyle? sheetStyle;

  /// Every [NothingBanner]'s look.
  final NothingStyle? bannerStyle;

  /// Every [NothingCommandPalette]'s look.
  final NothingStyle? commandPaletteStyle;

  /// Every [NothingCalendar]'s look, in the date pickers too.
  final NothingStyle? calendarStyle;

  /// Every [NothingRulerPicker]'s, [NothingDialPicker]'s and
  /// [NothingWheelPicker]'s look.
  final NothingStyle? pickerStyle;

  /// Every [NothingRating]'s look.
  final NothingStyle? ratingStyle;

  /// Every [NothingFileUpload]'s look.
  final NothingStyle? fileUploadStyle;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// A copy with the values given changed. New [colors] with no [textTheme]
  /// recolour the text and keep its sizes, weights and typeface.
  NothingThemeData copyWith({
    NothingColors? colors,
    NothingTextTheme? textTheme,
    NothingCorners? corners,
    NothingDensity? density,
    RawGlyphs? glyphs,
    NothingStyle? buttonStyle,
    NothingStyle? iconButtonStyle,
    NothingStyle? textFieldStyle,
    NothingStyle? checkboxStyle,
    NothingStyle? radioStyle,
    NothingStyle? switchStyle,
    NothingStyle? sliderStyle,
    NothingStyle? selectStyle,
    NothingStyle? menuStyle,
    NothingStyle? tabStyle,
    NothingStyle? segmentedStyle,
    NothingStyle? chipStyle,
    NothingStyle? cardStyle,
    NothingStyle? listTileStyle,
    NothingStyle? dialogStyle,
    NothingStyle? toastStyle,
    NothingStyle? progressStyle,
    NothingStyle? navigationStyle,
    NothingStyle? avatarStyle,
    NothingStyle? floatingActionButtonStyle,
    NothingStyle? linkStyle,
    NothingStyle? toggleGroupStyle,
    NothingStyle? toolbarStyle,
    NothingStyle? appBarStyle,
    NothingStyle? paginationStyle,
    NothingStyle? pageDotsStyle,
    NothingStyle? stepProgressStyle,
    NothingStyle? tooltipStyle,
    NothingStyle? popoverStyle,
    NothingStyle? sheetStyle,
    NothingStyle? bannerStyle,
    NothingStyle? commandPaletteStyle,
    NothingStyle? calendarStyle,
    NothingStyle? pickerStyle,
    NothingStyle? ratingStyle,
    NothingStyle? fileUploadStyle,
    NothingStyle? disclosureStyle,
    NothingStyle? listGroupStyle,
    NothingStyle? sectionHeaderStyle,
    NothingStyle? badgeStyle,
    NothingStyle? tagStyle,
    NothingStyle? mediaStyle,
    NothingStyle? descriptionListStyle,
    NothingStyle? timelineStyle,
    NothingStyle? tableStyle,
    NothingStyle? dataTableStyle,
    NothingStyle? treeStyle,
    NothingStyle? reorderableListStyle,
    NothingStyle? swipeActionsStyle,
    NothingStyle? refreshIndicatorStyle,
    NothingStyle? scrollAreaStyle,
    NothingStyle? splitViewStyle,
    NothingStyle? carouselStyle,
    NothingStyle? chatBubbleStyle,
    NothingStyle? statusViewStyle,
    NothingStyle? skeletonStyle,
    NothingStyle? meterStyle,
    NothingStyle? chartStyle,
    NothingStyle? statStyle,
    NothingStyle? swapStyle,
    NothingStyle? animatedRowsStyle,
    NothingStyle? counterStyle,
    NothingStyle? arrivingTextStyle,
    NothingStyle? followEndStyle,
    NothingStyle? workMarkStyle,
    NothingStyle? codeBlockStyle,
    NothingStyle? soundBarsStyle,
    NothingStyle? confirmStyle,
    NothingStyle? mentionsStyle,
    NothingStyle? imageViewerStyle,
    NothingStyle? boardStyle,
  }) => NothingThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : nothingRecolored(this.textTheme, this.colors, colors)),
    corners: corners ?? this.corners,
    density: density ?? this.density,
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
  static NothingThemeData lerp(
    NothingThemeData a,
    NothingThemeData b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    NothingStyle? s(NothingStyle? x, NothingStyle? y) => RawStyle.lerp(x, y, t);
    return NothingThemeData(
      colors: NothingColors.lerp(a.colors, b.colors, t),
      textTheme: NothingTextTheme.lerp(a.textTheme, b.textTheme, t),
      corners: NothingCorners.lerp(a.corners, b.corners, t),
      density: near.density,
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
    density,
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
      other is NothingThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<NothingColors>('colors', colors))
      ..add(DiagnosticsProperty<NothingCorners>('corners', corners))
      ..add(
        EnumProperty<NothingDensity>('density', density, defaultValue: null),
      );
  }
}

/// Gives a subtree Nothing's theme.
///
/// {@category Theme}
class NothingTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const NothingTheme({super.key, required this.data, required this.child});

  /// The theme.
  final NothingThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of Nothing's parts: 40 by 36 for a finger, as large as
  /// its buttons and its segments are drawn, and 24 by 24 for a pointer. A part drawn smaller takes a tap over that much round
  /// it. [NothingTheme] declares them unless a `RawTapTargetScope` over it
  /// declares the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: NothingApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size(40, 36));

  static final NothingThemeData _fallback = NothingThemeData.light();

  /// The theme above [context], or the light one when there is none.
  static NothingThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static NothingThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NothingScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets stronger tones.
    final sized = nothingAt(
      this.data,
      this.data.density ?? NothingDensity.of(context),
    );
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? nothingStrong(sized)
        : sized;
    final colors = data.colors;
    final themed = _NothingScope(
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
    properties.add(DiagnosticsProperty<NothingThemeData>('data', data));
  }
}

/// Where a route opened from [context] takes its themes: outside the part of the
/// look [context] stands in. What a part makes of the theme round it, as for words on
/// a fill, stays in the part. Not exported.
BuildContext nothingThemesFrom(BuildContext context) {
  var from = context;
  context.visitAncestorElements((element) {
    final scope = element.widget;
    if (scope is! _NothingScope) return true;
    if (scope.ofPart) from = element;
    return scope.ofPart;
  });
  return from;
}

class _NothingScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _NothingScope({
    required this.given,
    required this.page,
    required this.data,
    this.ofPart = false,
    required super.child,
  });

  // As the app gave it.
  final NothingThemeData given;

  // That, or its stronger form.
  final NothingThemeData page;

  // The same, or what it is on a filled piece.
  final NothingThemeData data;

  // Whether a part put it round what stands on it.
  final bool ofPart;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      NothingTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_NothingScope old) =>
      !identical(data, old.data) && data != old.data ||
      !identical(page, old.page) && page != old.page;
}

/// What stands on a piece filled with [fill] whose words are in [ink]: every
/// part in [child] takes its tones from the two. With no [fill] it is as on the
/// page. Not exported.
class NothingOnFill extends StatelessWidget {
  /// [child] on a piece filled with [fill].
  const NothingOnFill({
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
    final scope = context.dependOnInheritedWidgetOfExactType<_NothingScope>();
    final data = scope?.data ?? NothingTheme.of(context);
    return _NothingScope(
      ofPart: true,
      given: scope?.given ?? data,
      page: scope?.page ?? data,
      data: switch (fill) {
        final fill? => nothingOnFill(data, fill, ink),
        null => data,
      },
      child: child,
    );
  }
}

/// What floats over the page: [builder] gets the page's own theme, also where
/// it was opened from a filled piece. Not exported.
class NothingOverPage extends StatelessWidget {
  /// Builds with the page's theme.
  const NothingOverPage({super.key, required this.builder});

  /// What floats.
  final WidgetBuilder builder;

  /// The page's own theme at [context], for a route that is opened from there.
  static NothingThemeData themeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_NothingScope>()?.page ??
      NothingTheme.of(context);

  @override
  Widget build(BuildContext context) {
    final page = themeOf(context);
    final scope = context.dependOnInheritedWidgetOfExactType<_NothingScope>();
    return _NothingScope(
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
