import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../parts/board.dart';
import '../parts/button.dart';
import '../parts/card.dart';
import '../parts/chip.dart';
import '../parts/choices.dart';
import '../parts/confirm.dart';
import '../parts/dialog.dart';
import '../parts/image_viewer.dart';
import '../parts/kit.dart';
import '../parts/list_tile.dart';
import '../parts/mentions.dart';
import '../parts/navigation.dart';
import '../parts/progress.dart';
import '../parts/segmented.dart';
import '../parts/select.dart';
import '../parts/slider.dart';
import '../parts/tabs.dart';
import '../parts/text_field.dart';
import 'colors.dart';
import 'feel.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// Where a phone's bar with an app's places stands.
///
/// {@category Theme}
enum HyperBarPlace {
  /// Over the page, clear of its sides and its foot.
  floating,

  /// At the page's foot, from side to side.
  fixed,
}

/// Hyper's theme: its colours, its type, its feel, and one look for each
/// kind of part.
///
/// ```dart
/// HyperApp(
///   theme: HyperThemeData.light(
///     // Green in the whole app, and square corners on its cards.
///     feel: const HyperFeel(accent: Color(0xFF1E9E54)),
///     cardStyle: const HyperFeel(corners: 0).asStyle(),
///   ),
///   darkTheme: HyperThemeData.dark(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class HyperThemeData with Diagnosticable {
  /// Every value given.
  HyperThemeData({
    required this.colors,
    required this.textTheme,
    this.feel = HyperFeel.standard,
    this.density = RawDensity.standard,
    this.bar = HyperBarPlace.floating,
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
  }) : glyphs = glyphs ?? hyperGlyphs;

  /// The dark look: dark grey cards on a black page.
  factory HyperThemeData.dark({
    HyperFeel feel = HyperFeel.standard,
    RawDensity density = RawDensity.standard,
    HyperBarPlace bar = HyperBarPlace.floating,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    HyperStyle? buttonStyle,
    HyperStyle? iconButtonStyle,
    HyperStyle? textFieldStyle,
    HyperStyle? checkboxStyle,
    HyperStyle? radioStyle,
    HyperStyle? switchStyle,
    HyperStyle? sliderStyle,
    HyperStyle? selectStyle,
    HyperStyle? menuStyle,
    HyperStyle? tabStyle,
    HyperStyle? segmentedStyle,
    HyperStyle? chipStyle,
    HyperStyle? cardStyle,
    HyperStyle? listTileStyle,
    HyperStyle? dialogStyle,
    HyperStyle? toastStyle,
    HyperStyle? progressStyle,
    HyperStyle? navigationStyle,
    HyperStyle? avatarStyle,
    HyperStyle? floatingActionButtonStyle,
    HyperStyle? linkStyle,
    HyperStyle? toggleGroupStyle,
    HyperStyle? toolbarStyle,
    HyperStyle? appBarStyle,
    HyperStyle? paginationStyle,
    HyperStyle? pageDotsStyle,
    HyperStyle? stepProgressStyle,
    HyperStyle? tooltipStyle,
    HyperStyle? popoverStyle,
    HyperStyle? sheetStyle,
    HyperStyle? bannerStyle,
    HyperStyle? commandPaletteStyle,
    HyperStyle? calendarStyle,
    HyperStyle? pickerStyle,
    HyperStyle? ratingStyle,
    HyperStyle? fileUploadStyle,
    HyperStyle? disclosureStyle,
    HyperStyle? listGroupStyle,
    HyperStyle? sectionHeaderStyle,
    HyperStyle? badgeStyle,
    HyperStyle? tagStyle,
    HyperStyle? mediaStyle,
    HyperStyle? descriptionListStyle,
    HyperStyle? timelineStyle,
    HyperStyle? tableStyle,
    HyperStyle? dataTableStyle,
    HyperStyle? treeStyle,
    HyperStyle? reorderableListStyle,
    HyperStyle? swipeActionsStyle,
    HyperStyle? refreshIndicatorStyle,
    HyperStyle? scrollAreaStyle,
    HyperStyle? splitViewStyle,
    HyperStyle? carouselStyle,
    HyperStyle? chatBubbleStyle,
    HyperStyle? statusViewStyle,
    HyperStyle? skeletonStyle,
    HyperStyle? meterStyle,
    HyperStyle? chartStyle,
    HyperStyle? statStyle,
    HyperStyle? swapStyle,
    HyperStyle? animatedRowsStyle,
    HyperStyle? counterStyle,
    HyperStyle? arrivingTextStyle,
    HyperStyle? followEndStyle,
    HyperStyle? workMarkStyle,
    HyperStyle? codeBlockStyle,
    HyperStyle? soundBarsStyle,
    HyperStyle? confirmStyle,
    HyperStyle? mentionsStyle,
    HyperStyle? imageViewerStyle,
    HyperStyle? boardStyle,
  }) => HyperThemeData(
    colors: HyperColors.dark,
    textTheme: HyperTextTheme.from(HyperColors.dark, typeface: typeface),
    feel: feel,
    density: density,
    bar: bar,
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

  /// The light look: white cards on a pale grey page.
  factory HyperThemeData.light({
    HyperFeel feel = HyperFeel.standard,
    RawDensity density = RawDensity.standard,
    HyperBarPlace bar = HyperBarPlace.floating,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    HyperStyle? buttonStyle,
    HyperStyle? iconButtonStyle,
    HyperStyle? textFieldStyle,
    HyperStyle? checkboxStyle,
    HyperStyle? radioStyle,
    HyperStyle? switchStyle,
    HyperStyle? sliderStyle,
    HyperStyle? selectStyle,
    HyperStyle? menuStyle,
    HyperStyle? tabStyle,
    HyperStyle? segmentedStyle,
    HyperStyle? chipStyle,
    HyperStyle? cardStyle,
    HyperStyle? listTileStyle,
    HyperStyle? dialogStyle,
    HyperStyle? toastStyle,
    HyperStyle? progressStyle,
    HyperStyle? navigationStyle,
    HyperStyle? avatarStyle,
    HyperStyle? floatingActionButtonStyle,
    HyperStyle? linkStyle,
    HyperStyle? toggleGroupStyle,
    HyperStyle? toolbarStyle,
    HyperStyle? appBarStyle,
    HyperStyle? paginationStyle,
    HyperStyle? pageDotsStyle,
    HyperStyle? stepProgressStyle,
    HyperStyle? tooltipStyle,
    HyperStyle? popoverStyle,
    HyperStyle? sheetStyle,
    HyperStyle? bannerStyle,
    HyperStyle? commandPaletteStyle,
    HyperStyle? calendarStyle,
    HyperStyle? pickerStyle,
    HyperStyle? ratingStyle,
    HyperStyle? fileUploadStyle,
    HyperStyle? disclosureStyle,
    HyperStyle? listGroupStyle,
    HyperStyle? sectionHeaderStyle,
    HyperStyle? badgeStyle,
    HyperStyle? tagStyle,
    HyperStyle? mediaStyle,
    HyperStyle? descriptionListStyle,
    HyperStyle? timelineStyle,
    HyperStyle? tableStyle,
    HyperStyle? dataTableStyle,
    HyperStyle? treeStyle,
    HyperStyle? reorderableListStyle,
    HyperStyle? swipeActionsStyle,
    HyperStyle? refreshIndicatorStyle,
    HyperStyle? scrollAreaStyle,
    HyperStyle? splitViewStyle,
    HyperStyle? carouselStyle,
    HyperStyle? chatBubbleStyle,
    HyperStyle? statusViewStyle,
    HyperStyle? skeletonStyle,
    HyperStyle? meterStyle,
    HyperStyle? chartStyle,
    HyperStyle? statStyle,
    HyperStyle? swapStyle,
    HyperStyle? animatedRowsStyle,
    HyperStyle? counterStyle,
    HyperStyle? arrivingTextStyle,
    HyperStyle? followEndStyle,
    HyperStyle? workMarkStyle,
    HyperStyle? codeBlockStyle,
    HyperStyle? soundBarsStyle,
    HyperStyle? confirmStyle,
    HyperStyle? mentionsStyle,
    HyperStyle? imageViewerStyle,
    HyperStyle? boardStyle,
  }) => HyperThemeData(
    colors: HyperColors.light,
    textTheme: HyperTextTheme.from(HyperColors.light, typeface: typeface),
    feel: feel,
    density: density,
    bar: bar,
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

  /// The greys and inks.
  final HyperColors colors;

  /// The type.
  final HyperTextTheme textTheme;

  /// The look's feel; a value left null is [HyperFeel.standard]'s.
  final HyperFeel feel;

  /// How tight controls and rows stand.
  final RawDensity density;

  /// Whether a phone's bar floats over the page or stands at its foot.
  final HyperBarPlace bar;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [HyperButton]'s look.
  final HyperStyle? buttonStyle;

  /// Every [HyperIconButton]'s look.
  final HyperStyle? iconButtonStyle;

  /// Every [HyperTextField]'s look.
  final HyperStyle? textFieldStyle;

  /// Every [HyperCheckbox]'s look.
  final HyperStyle? checkboxStyle;

  /// Every [HyperRadio]'s look.
  final HyperStyle? radioStyle;

  /// Every [HyperSwitch]'s look.
  final HyperStyle? switchStyle;

  /// Every [HyperSlider]'s look.
  final HyperStyle? sliderStyle;

  /// Every [HyperSelect]'s field.
  final HyperStyle? selectStyle;

  /// Every menu's look: a [HyperMenu]'s and a [HyperSelect]'s.
  final HyperStyle? menuStyle;

  /// Every [HyperTabBar]'s look.
  final HyperStyle? tabStyle;

  /// Every [HyperSegmentedButton]'s look.
  final HyperStyle? segmentedStyle;

  /// Every [HyperChip]'s look.
  final HyperStyle? chipStyle;

  /// Every [HyperCard]'s look.
  final HyperStyle? cardStyle;

  /// Every [HyperListTile]'s look.
  final HyperStyle? listTileStyle;

  /// Every [HyperDialog]'s look.
  final HyperStyle? dialogStyle;

  /// Every toast's look.
  final HyperStyle? toastStyle;

  /// Every [HyperProgressBar]'s and [HyperSpinner]'s look.
  final HyperStyle? progressStyle;

  /// Every [HyperScaffold]'s places.
  final HyperStyle? navigationStyle;

  /// Every [HyperAvatar]'s look.
  final HyperStyle? avatarStyle;

  /// How every [HyperSwap] moves: its [RawStyle.motion].
  final HyperStyle? swapStyle;

  /// How the rows of every [HyperAnimatedRows] move: its [RawStyle.motion].
  final HyperStyle? animatedRowsStyle;

  /// How the digits of every [HyperCounter] move: its [RawStyle.motion].
  final HyperStyle? counterStyle;

  /// Every [HyperArrivingText]'s look.
  final HyperStyle? arrivingTextStyle;

  /// The look of every [HyperFollowEnd]'s button.
  final HyperStyle? followEndStyle;

  /// Every [HyperWorkMark]'s look.
  final HyperStyle? workMarkStyle;

  /// Every [HyperCodeBlock]'s look.
  final HyperStyle? codeBlockStyle;

  /// Every [HyperSoundBars]' look.
  final HyperStyle? soundBarsStyle;

  /// Every [HyperSlideToConfirm]'s and [HyperHoldToConfirm]'s look.
  final HyperStyle? confirmStyle;

  /// The list of every [HyperMentions], over [menuStyle], and its pieces'
  /// accent.
  final HyperStyle? mentionsStyle;

  /// The buttons of every image viewer ([showHyperImageViewer]).
  final HyperStyle? imageViewerStyle;

  /// The cards of every [HyperBoard].
  final HyperStyle? boardStyle;

  /// Every [HyperDisclosure]'s and [HyperAccordion]'s look.
  final HyperStyle? disclosureStyle;

  /// Every [HyperListGroup]'s look.
  final HyperStyle? listGroupStyle;

  /// Every [HyperSectionHeader]'s words.
  final HyperStyle? sectionHeaderStyle;

  /// Every [HyperBadge]'s look.
  final HyperStyle? badgeStyle;

  /// Every [HyperTag]'s look.
  final HyperStyle? tagStyle;

  /// Every [HyperMedia]'s frame.
  final HyperStyle? mediaStyle;

  /// Every [HyperDescriptionList]'s words.
  final HyperStyle? descriptionListStyle;

  /// Every [HyperTimeline]'s look.
  final HyperStyle? timelineStyle;

  /// Every [HyperTable]'s look.
  final HyperStyle? tableStyle;

  /// Every [HyperDataTable]'s look.
  final HyperStyle? dataTableStyle;

  /// Every [HyperTree]'s rows.
  final HyperStyle? treeStyle;

  /// Every [HyperReorderableList]'s look.
  final HyperStyle? reorderableListStyle;

  /// Every [HyperSwipeActions]' look.
  final HyperStyle? swipeActionsStyle;

  /// Every [HyperRefreshIndicator]'s look.
  final HyperStyle? refreshIndicatorStyle;

  /// Every [HyperScrollArea]'s bar.
  final HyperStyle? scrollAreaStyle;

  /// Every [HyperSplitView]'s divider.
  final HyperStyle? splitViewStyle;

  /// Every [HyperCarousel]'s look.
  final HyperStyle? carouselStyle;

  /// Every [HyperChatBubble]'s look.
  final HyperStyle? chatBubbleStyle;

  /// Every [HyperStatusView]'s look.
  final HyperStyle? statusViewStyle;

  /// Every [HyperSkeleton]'s look.
  final HyperStyle? skeletonStyle;

  /// Every [HyperMeter]'s look.
  final HyperStyle? meterStyle;

  /// Every chart's look, and a [HyperGauge]'s, a [HyperHeatmap]'s and
  /// a [HyperSparkline]'s.
  final HyperStyle? chartStyle;

  /// Every [HyperStat]'s look.
  final HyperStyle? statStyle;

  /// Every [HyperFloatingActionButton]'s look.
  final HyperStyle? floatingActionButtonStyle;

  /// Every [HyperLink]'s and [HyperBreadcrumb]'s words.
  final HyperStyle? linkStyle;

  /// Every [HyperToggleGroup]'s look.
  final HyperStyle? toggleGroupStyle;

  /// Every [HyperToolbar]'s bar.
  final HyperStyle? toolbarStyle;

  /// Every [HyperAppBar]'s bar.
  final HyperStyle? appBarStyle;

  /// Every [HyperPagination]'s look.
  final HyperStyle? paginationStyle;

  /// Every [HyperPageDots]' look.
  final HyperStyle? pageDotsStyle;

  /// Every [HyperStepProgress]' look.
  final HyperStyle? stepProgressStyle;

  /// Every [HyperTooltip]'s look.
  final HyperStyle? tooltipStyle;

  /// Every [HyperPopover]'s, [HyperHoverCard]'s and [HyperTour]'s
  /// card.
  final HyperStyle? popoverStyle;

  /// Every sheet's look: a [HyperSheet]'s, a [HyperSideSheet]'s and a
  /// [HyperActionSheet]'s.
  final HyperStyle? sheetStyle;

  /// Every [HyperBanner]'s look.
  final HyperStyle? bannerStyle;

  /// Every [HyperCommandPalette]'s look.
  final HyperStyle? commandPaletteStyle;

  /// Every [HyperCalendar]'s look, in the date pickers too.
  final HyperStyle? calendarStyle;

  /// Every [HyperRulerPicker]'s, [HyperDialPicker]'s and
  /// [HyperWheelPicker]'s look.
  final HyperStyle? pickerStyle;

  /// Every [HyperRating]'s look.
  final HyperStyle? ratingStyle;

  /// Every [HyperFileUpload]'s look.
  final HyperStyle? fileUploadStyle;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// A copy with the values given changed. New [colors] with no [textTheme]
  /// recolour the text and keep its sizes, weights and typeface.
  HyperThemeData copyWith({
    HyperColors? colors,
    HyperTextTheme? textTheme,
    HyperFeel? feel,
    RawDensity? density,
    HyperBarPlace? bar,
    RawGlyphs? glyphs,
    HyperStyle? buttonStyle,
    HyperStyle? iconButtonStyle,
    HyperStyle? textFieldStyle,
    HyperStyle? checkboxStyle,
    HyperStyle? radioStyle,
    HyperStyle? switchStyle,
    HyperStyle? sliderStyle,
    HyperStyle? selectStyle,
    HyperStyle? menuStyle,
    HyperStyle? tabStyle,
    HyperStyle? segmentedStyle,
    HyperStyle? chipStyle,
    HyperStyle? cardStyle,
    HyperStyle? listTileStyle,
    HyperStyle? dialogStyle,
    HyperStyle? toastStyle,
    HyperStyle? progressStyle,
    HyperStyle? navigationStyle,
    HyperStyle? avatarStyle,
    HyperStyle? floatingActionButtonStyle,
    HyperStyle? linkStyle,
    HyperStyle? toggleGroupStyle,
    HyperStyle? toolbarStyle,
    HyperStyle? appBarStyle,
    HyperStyle? paginationStyle,
    HyperStyle? pageDotsStyle,
    HyperStyle? stepProgressStyle,
    HyperStyle? tooltipStyle,
    HyperStyle? popoverStyle,
    HyperStyle? sheetStyle,
    HyperStyle? bannerStyle,
    HyperStyle? commandPaletteStyle,
    HyperStyle? calendarStyle,
    HyperStyle? pickerStyle,
    HyperStyle? ratingStyle,
    HyperStyle? fileUploadStyle,
    HyperStyle? disclosureStyle,
    HyperStyle? listGroupStyle,
    HyperStyle? sectionHeaderStyle,
    HyperStyle? badgeStyle,
    HyperStyle? tagStyle,
    HyperStyle? mediaStyle,
    HyperStyle? descriptionListStyle,
    HyperStyle? timelineStyle,
    HyperStyle? tableStyle,
    HyperStyle? dataTableStyle,
    HyperStyle? treeStyle,
    HyperStyle? reorderableListStyle,
    HyperStyle? swipeActionsStyle,
    HyperStyle? refreshIndicatorStyle,
    HyperStyle? scrollAreaStyle,
    HyperStyle? splitViewStyle,
    HyperStyle? carouselStyle,
    HyperStyle? chatBubbleStyle,
    HyperStyle? statusViewStyle,
    HyperStyle? skeletonStyle,
    HyperStyle? meterStyle,
    HyperStyle? chartStyle,
    HyperStyle? statStyle,
    HyperStyle? swapStyle,
    HyperStyle? animatedRowsStyle,
    HyperStyle? counterStyle,
    HyperStyle? arrivingTextStyle,
    HyperStyle? followEndStyle,
    HyperStyle? workMarkStyle,
    HyperStyle? codeBlockStyle,
    HyperStyle? soundBarsStyle,
    HyperStyle? confirmStyle,
    HyperStyle? mentionsStyle,
    HyperStyle? imageViewerStyle,
    HyperStyle? boardStyle,
  }) => HyperThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : hyperRecolored(this.textTheme, this.colors, colors)),
    feel: feel ?? this.feel,
    density: density ?? this.density,
    bar: bar ?? this.bar,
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

  /// This on a page with a ground of its own, as `HyperScene` sets it: the
  /// colours are [HyperColors.scene]'s for [shade], and the words follow them.
  /// Without a shade the ground is a picture and the look stays as it is, only
  /// that dialogs, menus and bars are glass ([HyperColors.onPicture]).
  HyperThemeData onScene(Color? shade) => copyWith(
    colors: shade == null ? colors.onPicture : HyperColors.scene(shade),
  );

  /// Between [a] and [b] by [t]: colours, type, the feel and the parts' styles blend; the
  /// rest switches at the middle.
  static HyperThemeData lerp(HyperThemeData a, HyperThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    HyperStyle? s(HyperStyle? x, HyperStyle? y) => RawStyle.lerp(x, y, t);
    return HyperThemeData(
      colors: HyperColors.lerp(a.colors, b.colors, t),
      textTheme: HyperTextTheme.lerp(a.textTheme, b.textTheme, t),
      feel: HyperFeel.lerp(a.feel, b.feel, t),
      density: RawDensity.lerp(a.density, b.density, t),
      bar: near.bar,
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
    feel,
    density,
    bar,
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
      other is HyperThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<HyperColors>('colors', colors))
      ..add(DiagnosticsProperty<HyperFeel>('feel', feel))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
      ..add(EnumProperty<HyperBarPlace>('bar', bar));
  }
}

/// Gives a subtree Hyper's theme.
///
/// {@category Theme}
class HyperTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const HyperTheme({super.key, required this.data, required this.child});

  /// The theme.
  final HyperThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of Hyper's parts: 44 by 44 for a finger, 24
  /// by 24 for a pointer. A part drawn smaller takes a tap over that much round
  /// it. [HyperTheme] declares them unless a `RawTapTargetScope` over it
  /// declares the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: HyperApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final HyperThemeData _fallback = HyperThemeData.light();

  /// The theme above [context], or the light one when there is none.
  static HyperThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static HyperThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_HyperScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? hyperStrong(this.data)
        : this.data;
    final colors = data.colors;
    final accent = data.feel.accent ?? colors.accent;
    final themed = _HyperScope(
      theme: this,
      data: data,
      child: IconTheme(
        data: IconThemeData(
          color: colors.ink,
          size: 22,
          applyTextScaling: true,
        ),
        child: DefaultSelectionStyle(
          cursorColor: accent,
          selectionColor: accent.withValues(alpha: 0.26),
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
    properties.add(DiagnosticsProperty<HyperThemeData>('data', data));
  }
}

class _HyperScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _HyperScope({
    required this.theme,
    required this.data,
    required super.child,
  });

  final HyperTheme theme;

  // The theme's own, or its stronger form.
  final HyperThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      HyperTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_HyperScope old) => data != old.data;
}
