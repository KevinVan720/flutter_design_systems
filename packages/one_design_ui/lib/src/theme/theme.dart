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
import 'feel.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// Where a phone's bar with an app's places stands.
///
/// {@category Theme}
enum OneBarPlace {
  /// Over the page, clear of its sides and its foot.
  floating,

  /// At the page's foot, from side to side.
  fixed,
}

/// One UI's theme: its colours, its type, its feel, and one look for each
/// kind of part.
///
/// ```dart
/// OneApp(
///   theme: OneThemeData.light(
///     // Green in the whole app, and no empty part over its pages.
///     feel: const OneFeel(accent: Color(0xFF1E9E54), headroom: 0),
///     // No lines between the rows of its groups.
///     listGroupStyle: const OneFeel(lines: false).asStyle(),
///   ),
///   darkTheme: OneThemeData.dark(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class OneThemeData with Diagnosticable {
  /// Every value given.
  OneThemeData({
    required this.colors,
    required this.textTheme,
    this.feel = OneFeel.standard,
    this.density = RawDensity.standard,
    this.bar = OneBarPlace.floating,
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
  }) : glyphs = glyphs ?? oneGlyphs;

  /// The dark look: dark grey groups on a black page.
  factory OneThemeData.dark({
    OneColors colors = OneColors.dark,
    OneFeel feel = OneFeel.standard,
    RawDensity density = RawDensity.standard,
    OneBarPlace bar = OneBarPlace.floating,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    OneStyle? buttonStyle,
    OneStyle? iconButtonStyle,
    OneStyle? textFieldStyle,
    OneStyle? checkboxStyle,
    OneStyle? radioStyle,
    OneStyle? switchStyle,
    OneStyle? sliderStyle,
    OneStyle? selectStyle,
    OneStyle? menuStyle,
    OneStyle? tabStyle,
    OneStyle? segmentedStyle,
    OneStyle? chipStyle,
    OneStyle? cardStyle,
    OneStyle? listTileStyle,
    OneStyle? dialogStyle,
    OneStyle? toastStyle,
    OneStyle? progressStyle,
    OneStyle? navigationStyle,
    OneStyle? avatarStyle,
    OneStyle? floatingActionButtonStyle,
    OneStyle? linkStyle,
    OneStyle? toggleGroupStyle,
    OneStyle? toolbarStyle,
    OneStyle? appBarStyle,
    OneStyle? paginationStyle,
    OneStyle? pageDotsStyle,
    OneStyle? stepProgressStyle,
    OneStyle? tooltipStyle,
    OneStyle? popoverStyle,
    OneStyle? sheetStyle,
    OneStyle? bannerStyle,
    OneStyle? commandPaletteStyle,
    OneStyle? calendarStyle,
    OneStyle? pickerStyle,
    OneStyle? ratingStyle,
    OneStyle? fileUploadStyle,
    OneStyle? disclosureStyle,
    OneStyle? listGroupStyle,
    OneStyle? sectionHeaderStyle,
    OneStyle? badgeStyle,
    OneStyle? tagStyle,
    OneStyle? mediaStyle,
    OneStyle? descriptionListStyle,
    OneStyle? timelineStyle,
    OneStyle? tableStyle,
    OneStyle? dataTableStyle,
    OneStyle? treeStyle,
    OneStyle? reorderableListStyle,
    OneStyle? swipeActionsStyle,
    OneStyle? refreshIndicatorStyle,
    OneStyle? scrollAreaStyle,
    OneStyle? splitViewStyle,
    OneStyle? carouselStyle,
    OneStyle? chatBubbleStyle,
    OneStyle? statusViewStyle,
    OneStyle? skeletonStyle,
    OneStyle? meterStyle,
    OneStyle? chartStyle,
    OneStyle? statStyle,
    OneStyle? swapStyle,
    OneStyle? animatedRowsStyle,
    OneStyle? counterStyle,
    OneStyle? arrivingTextStyle,
    OneStyle? followEndStyle,
    OneStyle? workMarkStyle,
    OneStyle? codeBlockStyle,
    OneStyle? soundBarsStyle,
    OneStyle? confirmStyle,
    OneStyle? mentionsStyle,
    OneStyle? imageViewerStyle,
    OneStyle? boardStyle,
  }) => OneThemeData(
    colors: colors,
    textTheme: OneTextTheme.from(colors, typeface: typeface),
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

  /// The light look: white groups on a pale grey page.
  factory OneThemeData.light({
    OneColors colors = OneColors.light,
    OneFeel feel = OneFeel.standard,
    RawDensity density = RawDensity.standard,
    OneBarPlace bar = OneBarPlace.floating,
    RawTypeface? typeface,
    RawGlyphs? glyphs,
    OneStyle? buttonStyle,
    OneStyle? iconButtonStyle,
    OneStyle? textFieldStyle,
    OneStyle? checkboxStyle,
    OneStyle? radioStyle,
    OneStyle? switchStyle,
    OneStyle? sliderStyle,
    OneStyle? selectStyle,
    OneStyle? menuStyle,
    OneStyle? tabStyle,
    OneStyle? segmentedStyle,
    OneStyle? chipStyle,
    OneStyle? cardStyle,
    OneStyle? listTileStyle,
    OneStyle? dialogStyle,
    OneStyle? toastStyle,
    OneStyle? progressStyle,
    OneStyle? navigationStyle,
    OneStyle? avatarStyle,
    OneStyle? floatingActionButtonStyle,
    OneStyle? linkStyle,
    OneStyle? toggleGroupStyle,
    OneStyle? toolbarStyle,
    OneStyle? appBarStyle,
    OneStyle? paginationStyle,
    OneStyle? pageDotsStyle,
    OneStyle? stepProgressStyle,
    OneStyle? tooltipStyle,
    OneStyle? popoverStyle,
    OneStyle? sheetStyle,
    OneStyle? bannerStyle,
    OneStyle? commandPaletteStyle,
    OneStyle? calendarStyle,
    OneStyle? pickerStyle,
    OneStyle? ratingStyle,
    OneStyle? fileUploadStyle,
    OneStyle? disclosureStyle,
    OneStyle? listGroupStyle,
    OneStyle? sectionHeaderStyle,
    OneStyle? badgeStyle,
    OneStyle? tagStyle,
    OneStyle? mediaStyle,
    OneStyle? descriptionListStyle,
    OneStyle? timelineStyle,
    OneStyle? tableStyle,
    OneStyle? dataTableStyle,
    OneStyle? treeStyle,
    OneStyle? reorderableListStyle,
    OneStyle? swipeActionsStyle,
    OneStyle? refreshIndicatorStyle,
    OneStyle? scrollAreaStyle,
    OneStyle? splitViewStyle,
    OneStyle? carouselStyle,
    OneStyle? chatBubbleStyle,
    OneStyle? statusViewStyle,
    OneStyle? skeletonStyle,
    OneStyle? meterStyle,
    OneStyle? chartStyle,
    OneStyle? statStyle,
    OneStyle? swapStyle,
    OneStyle? animatedRowsStyle,
    OneStyle? counterStyle,
    OneStyle? arrivingTextStyle,
    OneStyle? followEndStyle,
    OneStyle? workMarkStyle,
    OneStyle? codeBlockStyle,
    OneStyle? soundBarsStyle,
    OneStyle? confirmStyle,
    OneStyle? mentionsStyle,
    OneStyle? imageViewerStyle,
    OneStyle? boardStyle,
  }) => OneThemeData(
    colors: colors,
    textTheme: OneTextTheme.from(colors, typeface: typeface),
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

  /// The colours.
  final OneColors colors;

  /// The type.
  final OneTextTheme textTheme;

  /// The look's feel; a value left null is [OneFeel.standard]'s.
  final OneFeel feel;

  /// How tight controls and rows stand.
  final RawDensity density;

  /// Whether a phone's bar floats over the page or stands at its foot.
  final OneBarPlace bar;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [OneButton]'s look.
  final OneStyle? buttonStyle;

  /// Every [OneIconButton]'s look.
  final OneStyle? iconButtonStyle;

  /// Every [OneTextField]'s look.
  final OneStyle? textFieldStyle;

  /// Every [OneCheckbox]'s look.
  final OneStyle? checkboxStyle;

  /// Every [OneRadio]'s look.
  final OneStyle? radioStyle;

  /// Every [OneSwitch]'s look.
  final OneStyle? switchStyle;

  /// Every [OneSlider]'s look.
  final OneStyle? sliderStyle;

  /// Every [OneSelect]'s field.
  final OneStyle? selectStyle;

  /// Every menu's look: an [OneMenu]'s and an [OneSelect]'s.
  final OneStyle? menuStyle;

  /// Every [OneTabBar]'s look.
  final OneStyle? tabStyle;

  /// Every [OneSegmentedButton]'s look.
  final OneStyle? segmentedStyle;

  /// Every [OneChip]'s look.
  final OneStyle? chipStyle;

  /// Every [OneCard]'s look.
  final OneStyle? cardStyle;

  /// Every [OneListTile]'s look.
  final OneStyle? listTileStyle;

  /// Every [OneDialog]'s look.
  final OneStyle? dialogStyle;

  /// Every toast's look.
  final OneStyle? toastStyle;

  /// Every [OneProgressBar]'s and [OneSpinner]'s look.
  final OneStyle? progressStyle;

  /// Every [OneScaffold]'s places.
  final OneStyle? navigationStyle;

  /// Every [OneAvatar]'s look.
  final OneStyle? avatarStyle;

  /// How every [OneSwap] moves: its [RawStyle.motion].
  final OneStyle? swapStyle;

  /// How the rows of every [OneAnimatedRows] move: its [RawStyle.motion].
  final OneStyle? animatedRowsStyle;

  /// How the digits of every [OneCounter] move: its [RawStyle.motion].
  final OneStyle? counterStyle;

  /// Every [OneArrivingText]'s look.
  final OneStyle? arrivingTextStyle;

  /// The look of every [OneFollowEnd]'s button.
  final OneStyle? followEndStyle;

  /// Every [OneWorkMark]'s look.
  final OneStyle? workMarkStyle;

  /// Every [OneCodeBlock]'s look.
  final OneStyle? codeBlockStyle;

  /// Every [OneSoundBars]' look.
  final OneStyle? soundBarsStyle;

  /// Every [OneSlideToConfirm]'s and [OneHoldToConfirm]'s look.
  final OneStyle? confirmStyle;

  /// The list of every [OneMentions], over [menuStyle], and its pieces'
  /// accent.
  final OneStyle? mentionsStyle;

  /// The buttons of every image viewer ([showOneImageViewer]).
  final OneStyle? imageViewerStyle;

  /// The cards of every [OneBoard].
  final OneStyle? boardStyle;

  /// Every [OneDisclosure]'s and [OneAccordion]'s look.
  final OneStyle? disclosureStyle;

  /// Every [OneListGroup]'s look.
  final OneStyle? listGroupStyle;

  /// Every [OneSectionHeader]'s words.
  final OneStyle? sectionHeaderStyle;

  /// Every [OneBadge]'s look.
  final OneStyle? badgeStyle;

  /// Every [OneTag]'s look.
  final OneStyle? tagStyle;

  /// Every [OneMedia]'s frame.
  final OneStyle? mediaStyle;

  /// Every [OneDescriptionList]'s words.
  final OneStyle? descriptionListStyle;

  /// Every [OneTimeline]'s look.
  final OneStyle? timelineStyle;

  /// Every [OneTable]'s look.
  final OneStyle? tableStyle;

  /// Every [OneDataTable]'s look.
  final OneStyle? dataTableStyle;

  /// Every [OneTree]'s rows.
  final OneStyle? treeStyle;

  /// Every [OneReorderableList]'s look.
  final OneStyle? reorderableListStyle;

  /// Every [OneSwipeActions]' look.
  final OneStyle? swipeActionsStyle;

  /// Every [OneRefreshIndicator]'s look.
  final OneStyle? refreshIndicatorStyle;

  /// Every [OneScrollArea]'s bar.
  final OneStyle? scrollAreaStyle;

  /// Every [OneSplitView]'s divider.
  final OneStyle? splitViewStyle;

  /// Every [OneCarousel]'s look.
  final OneStyle? carouselStyle;

  /// Every [OneChatBubble]'s look.
  final OneStyle? chatBubbleStyle;

  /// Every [OneStatusView]'s look.
  final OneStyle? statusViewStyle;

  /// Every [OneSkeleton]'s look.
  final OneStyle? skeletonStyle;

  /// Every [OneMeter]'s look.
  final OneStyle? meterStyle;

  /// Every chart's look, and an [OneGauge]'s, an [OneHeatmap]'s and
  /// an [OneSparkline]'s.
  final OneStyle? chartStyle;

  /// Every [OneStat]'s look.
  final OneStyle? statStyle;

  /// Every [OneFloatingActionButton]'s look.
  final OneStyle? floatingActionButtonStyle;

  /// Every [OneLink]'s and [OneBreadcrumb]'s words.
  final OneStyle? linkStyle;

  /// Every [OneToggleGroup]'s look.
  final OneStyle? toggleGroupStyle;

  /// Every [OneToolbar]'s bar.
  final OneStyle? toolbarStyle;

  /// Every [OneAppBar]'s bar.
  final OneStyle? appBarStyle;

  /// Every [OnePagination]'s look.
  final OneStyle? paginationStyle;

  /// Every [OnePageDots]' look.
  final OneStyle? pageDotsStyle;

  /// Every [OneStepProgress]' look.
  final OneStyle? stepProgressStyle;

  /// Every [OneTooltip]'s look.
  final OneStyle? tooltipStyle;

  /// Every [OnePopover]'s, [OneHoverCard]'s and [OneTour]'s
  /// card.
  final OneStyle? popoverStyle;

  /// Every sheet's look: an [OneSheet]'s, an [OneSideSheet]'s and an
  /// [OneActionSheet]'s.
  final OneStyle? sheetStyle;

  /// Every [OneBanner]'s look.
  final OneStyle? bannerStyle;

  /// Every [OneCommandPalette]'s look.
  final OneStyle? commandPaletteStyle;

  /// Every [OneCalendar]'s look, in the date pickers too.
  final OneStyle? calendarStyle;

  /// Every [OneRulerPicker]'s, [OneDialPicker]'s and
  /// [OneWheelPicker]'s look.
  final OneStyle? pickerStyle;

  /// Every [OneRating]'s look.
  final OneStyle? ratingStyle;

  /// Every [OneFileUpload]'s look.
  final OneStyle? fileUploadStyle;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// A copy with the values given changed. New [colors] with no [textTheme]
  /// recolour the text and keep its sizes, weights and typeface.
  OneThemeData copyWith({
    OneColors? colors,
    OneTextTheme? textTheme,
    OneFeel? feel,
    RawDensity? density,
    OneBarPlace? bar,
    RawGlyphs? glyphs,
    OneStyle? buttonStyle,
    OneStyle? iconButtonStyle,
    OneStyle? textFieldStyle,
    OneStyle? checkboxStyle,
    OneStyle? radioStyle,
    OneStyle? switchStyle,
    OneStyle? sliderStyle,
    OneStyle? selectStyle,
    OneStyle? menuStyle,
    OneStyle? tabStyle,
    OneStyle? segmentedStyle,
    OneStyle? chipStyle,
    OneStyle? cardStyle,
    OneStyle? listTileStyle,
    OneStyle? dialogStyle,
    OneStyle? toastStyle,
    OneStyle? progressStyle,
    OneStyle? navigationStyle,
    OneStyle? avatarStyle,
    OneStyle? floatingActionButtonStyle,
    OneStyle? linkStyle,
    OneStyle? toggleGroupStyle,
    OneStyle? toolbarStyle,
    OneStyle? appBarStyle,
    OneStyle? paginationStyle,
    OneStyle? pageDotsStyle,
    OneStyle? stepProgressStyle,
    OneStyle? tooltipStyle,
    OneStyle? popoverStyle,
    OneStyle? sheetStyle,
    OneStyle? bannerStyle,
    OneStyle? commandPaletteStyle,
    OneStyle? calendarStyle,
    OneStyle? pickerStyle,
    OneStyle? ratingStyle,
    OneStyle? fileUploadStyle,
    OneStyle? disclosureStyle,
    OneStyle? listGroupStyle,
    OneStyle? sectionHeaderStyle,
    OneStyle? badgeStyle,
    OneStyle? tagStyle,
    OneStyle? mediaStyle,
    OneStyle? descriptionListStyle,
    OneStyle? timelineStyle,
    OneStyle? tableStyle,
    OneStyle? dataTableStyle,
    OneStyle? treeStyle,
    OneStyle? reorderableListStyle,
    OneStyle? swipeActionsStyle,
    OneStyle? refreshIndicatorStyle,
    OneStyle? scrollAreaStyle,
    OneStyle? splitViewStyle,
    OneStyle? carouselStyle,
    OneStyle? chatBubbleStyle,
    OneStyle? statusViewStyle,
    OneStyle? skeletonStyle,
    OneStyle? meterStyle,
    OneStyle? chartStyle,
    OneStyle? statStyle,
    OneStyle? swapStyle,
    OneStyle? animatedRowsStyle,
    OneStyle? counterStyle,
    OneStyle? arrivingTextStyle,
    OneStyle? followEndStyle,
    OneStyle? workMarkStyle,
    OneStyle? codeBlockStyle,
    OneStyle? soundBarsStyle,
    OneStyle? confirmStyle,
    OneStyle? mentionsStyle,
    OneStyle? imageViewerStyle,
    OneStyle? boardStyle,
  }) => OneThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : oneRecolored(this.textTheme, this.colors, colors)),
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

  /// Between [a] and [b] by [t]: colours, type, the feel and the parts' styles blend; the
  /// rest switches at the middle.
  static OneThemeData lerp(OneThemeData a, OneThemeData b, double t) {
    if (identical(a, b)) return a;
    final near = t < 0.5 ? a : b;
    OneStyle? s(OneStyle? x, OneStyle? y) => RawStyle.lerp(x, y, t);
    return OneThemeData(
      colors: OneColors.lerp(a.colors, b.colors, t),
      textTheme: OneTextTheme.lerp(a.textTheme, b.textTheme, t),
      feel: OneFeel.lerp(a.feel, b.feel, t),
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
      other is OneThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<OneColors>('colors', colors))
      ..add(DiagnosticsProperty<OneFeel>('feel', feel))
      ..add(DiagnosticsProperty<RawDensity>('density', density))
      ..add(EnumProperty<OneBarPlace>('bar', bar));
  }
}

/// Gives a subtree One UI's theme.
///
/// {@category Theme}
class OneTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const OneTheme({super.key, required this.data, required this.child});

  /// The theme.
  final OneThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of One UI's parts: 44 by 44 for a finger, 24
  /// by 24 for a pointer. A part drawn smaller takes a tap over that much round
  /// it. [OneTheme] declares them unless a `RawTapTargetScope` over it
  /// declares the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: OneApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final OneThemeData _fallback = OneThemeData.light();

  /// The theme above [context], or the light one when there is none.
  static OneThemeData of(BuildContext context) => maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static OneThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OneScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? oneStrong(this.data)
        : this.data;
    final colors = data.colors;
    final accent = data.feel.accent ?? colors.accent;
    final themed = _OneScope(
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
    properties.add(DiagnosticsProperty<OneThemeData>('data', data));
  }
}

class _OneScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _OneScope({
    required this.theme,
    required this.data,
    required super.child,
  });

  final OneTheme theme;

  // The theme's own, or its stronger form.
  final OneThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      OneTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_OneScope old) => data != old.data;
}
