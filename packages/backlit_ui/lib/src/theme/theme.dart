import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/lamps.dart';
import 'colors.dart';
import 'effects.dart';
import 'strong.dart';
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
    BacklitStyle? disclosureStyle,
    BacklitStyle? listGroupStyle,
    BacklitStyle? sectionHeaderStyle,
    BacklitStyle? badgeStyle,
    BacklitStyle? tagStyle,
    BacklitStyle? mediaStyle,
    BacklitStyle? descriptionListStyle,
    BacklitStyle? timelineStyle,
    BacklitStyle? tableStyle,
    BacklitStyle? dataTableStyle,
    BacklitStyle? treeStyle,
    BacklitStyle? reorderableListStyle,
    BacklitStyle? swipeActionsStyle,
    BacklitStyle? refreshIndicatorStyle,
    BacklitStyle? scrollAreaStyle,
    BacklitStyle? splitViewStyle,
    BacklitStyle? carouselStyle,
    BacklitStyle? chatBubbleStyle,
    BacklitStyle? statusViewStyle,
    BacklitStyle? skeletonStyle,
    BacklitStyle? meterStyle,
    BacklitStyle? chartStyle,
    BacklitStyle? statStyle,
    BacklitStyle? swapStyle,
    BacklitStyle? animatedRowsStyle,
    BacklitStyle? counterStyle,
    BacklitStyle? arrivingTextStyle,
    BacklitStyle? followEndStyle,
    BacklitStyle? workMarkStyle,
    BacklitStyle? codeBlockStyle,
    BacklitStyle? soundBarsStyle,
    BacklitStyle? confirmStyle,
    BacklitStyle? mentionsStyle,
    BacklitStyle? imageViewerStyle,
    BacklitStyle? boardStyle,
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
    BacklitStyle? disclosureStyle,
    BacklitStyle? listGroupStyle,
    BacklitStyle? sectionHeaderStyle,
    BacklitStyle? badgeStyle,
    BacklitStyle? tagStyle,
    BacklitStyle? mediaStyle,
    BacklitStyle? descriptionListStyle,
    BacklitStyle? timelineStyle,
    BacklitStyle? tableStyle,
    BacklitStyle? dataTableStyle,
    BacklitStyle? treeStyle,
    BacklitStyle? reorderableListStyle,
    BacklitStyle? swipeActionsStyle,
    BacklitStyle? refreshIndicatorStyle,
    BacklitStyle? scrollAreaStyle,
    BacklitStyle? splitViewStyle,
    BacklitStyle? carouselStyle,
    BacklitStyle? chatBubbleStyle,
    BacklitStyle? statusViewStyle,
    BacklitStyle? skeletonStyle,
    BacklitStyle? meterStyle,
    BacklitStyle? chartStyle,
    BacklitStyle? statStyle,
    BacklitStyle? swapStyle,
    BacklitStyle? animatedRowsStyle,
    BacklitStyle? counterStyle,
    BacklitStyle? arrivingTextStyle,
    BacklitStyle? followEndStyle,
    BacklitStyle? workMarkStyle,
    BacklitStyle? codeBlockStyle,
    BacklitStyle? soundBarsStyle,
    BacklitStyle? confirmStyle,
    BacklitStyle? mentionsStyle,
    BacklitStyle? imageViewerStyle,
    BacklitStyle? boardStyle,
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

  /// Every menu's look: a [BacklitMenu]'s and a [BacklitSelect]'s.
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

  /// How every [BacklitSwap] moves: its [RawStyle.motion].
  final BacklitStyle? swapStyle;

  /// How the rows of every [BacklitAnimatedRows] move: its [RawStyle.motion].
  final BacklitStyle? animatedRowsStyle;

  /// How the digits of every [BacklitCounter] move: its [RawStyle.motion].
  final BacklitStyle? counterStyle;

  /// Every [BacklitArrivingText]'s look.
  final BacklitStyle? arrivingTextStyle;

  /// The look of every [BacklitFollowEnd]'s button.
  final BacklitStyle? followEndStyle;

  /// Every [BacklitWorkMark]'s look.
  final BacklitStyle? workMarkStyle;

  /// Every [BacklitCodeBlock]'s look.
  final BacklitStyle? codeBlockStyle;

  /// Every [BacklitSoundBars]' look.
  final BacklitStyle? soundBarsStyle;

  /// Every [BacklitSlideToConfirm]'s and [BacklitHoldToConfirm]'s look.
  final BacklitStyle? confirmStyle;

  /// The list of every [BacklitMentions], over [menuStyle], and its pieces'
  /// light.
  final BacklitStyle? mentionsStyle;

  /// The buttons of every image viewer ([showBacklitImageViewer]).
  final BacklitStyle? imageViewerStyle;

  /// The cards of every [BacklitBoard].
  final BacklitStyle? boardStyle;

  /// Every [BacklitDisclosure]'s and [BacklitAccordion]'s look.
  final BacklitStyle? disclosureStyle;

  /// Every [BacklitListGroup]'s look.
  final BacklitStyle? listGroupStyle;

  /// Every [BacklitSectionHeader]'s words.
  final BacklitStyle? sectionHeaderStyle;

  /// Every [BacklitBadge]'s look.
  final BacklitStyle? badgeStyle;

  /// Every [BacklitTag]'s look.
  final BacklitStyle? tagStyle;

  /// Every [BacklitMedia]'s frame.
  final BacklitStyle? mediaStyle;

  /// Every [BacklitDescriptionList]'s words.
  final BacklitStyle? descriptionListStyle;

  /// Every [BacklitTimeline]'s look.
  final BacklitStyle? timelineStyle;

  /// Every [BacklitTable]'s look.
  final BacklitStyle? tableStyle;

  /// Every [BacklitDataTable]'s look.
  final BacklitStyle? dataTableStyle;

  /// Every [BacklitTree]'s rows.
  final BacklitStyle? treeStyle;

  /// Every [BacklitReorderableList]'s look.
  final BacklitStyle? reorderableListStyle;

  /// Every [BacklitSwipeActions]' look.
  final BacklitStyle? swipeActionsStyle;

  /// Every [BacklitRefreshIndicator]'s look.
  final BacklitStyle? refreshIndicatorStyle;

  /// Every [BacklitScrollArea]'s bar.
  final BacklitStyle? scrollAreaStyle;

  /// Every [BacklitSplitView]'s divider.
  final BacklitStyle? splitViewStyle;

  /// Every [BacklitCarousel]'s look.
  final BacklitStyle? carouselStyle;

  /// Every [BacklitChatBubble]'s look.
  final BacklitStyle? chatBubbleStyle;

  /// Every [BacklitStatusView]'s look.
  final BacklitStyle? statusViewStyle;

  /// Every [BacklitSkeleton]'s look.
  final BacklitStyle? skeletonStyle;

  /// Every [BacklitMeter]'s look.
  final BacklitStyle? meterStyle;

  /// Every chart's look, and a [BacklitGauge]'s, a [BacklitHeatmap]'s and
  /// a [BacklitSparkline]'s.
  final BacklitStyle? chartStyle;

  /// Every [BacklitStat]'s look.
  final BacklitStyle? statStyle;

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

  /// Every sheet's look: a [BacklitSheet]'s, a [BacklitSideSheet]'s and an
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

  /// A copy with the values given changed. New [colors] with no [textTheme]
  /// recolour the text and keep its sizes, weights and typeface.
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
    BacklitStyle? disclosureStyle,
    BacklitStyle? listGroupStyle,
    BacklitStyle? sectionHeaderStyle,
    BacklitStyle? badgeStyle,
    BacklitStyle? tagStyle,
    BacklitStyle? mediaStyle,
    BacklitStyle? descriptionListStyle,
    BacklitStyle? timelineStyle,
    BacklitStyle? tableStyle,
    BacklitStyle? dataTableStyle,
    BacklitStyle? treeStyle,
    BacklitStyle? reorderableListStyle,
    BacklitStyle? swipeActionsStyle,
    BacklitStyle? refreshIndicatorStyle,
    BacklitStyle? scrollAreaStyle,
    BacklitStyle? splitViewStyle,
    BacklitStyle? carouselStyle,
    BacklitStyle? chatBubbleStyle,
    BacklitStyle? statusViewStyle,
    BacklitStyle? skeletonStyle,
    BacklitStyle? meterStyle,
    BacklitStyle? chartStyle,
    BacklitStyle? statStyle,
    BacklitStyle? swapStyle,
    BacklitStyle? animatedRowsStyle,
    BacklitStyle? counterStyle,
    BacklitStyle? arrivingTextStyle,
    BacklitStyle? followEndStyle,
    BacklitStyle? workMarkStyle,
    BacklitStyle? codeBlockStyle,
    BacklitStyle? soundBarsStyle,
    BacklitStyle? confirmStyle,
    BacklitStyle? mentionsStyle,
    BacklitStyle? imageViewerStyle,
    BacklitStyle? boardStyle,
  }) => BacklitThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : backlitRecolored(this.textTheme, this.colors, colors)),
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

  /// The line of keyboard focus: in the lamps' colour, without light in ink.
  Color get focusLine =>
      effects.light == 0 ? colors.ink : lamps.focusLine(colors.brightness);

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
/// For someone who asks their system for more contrast it gives
/// [BacklitColors.strong], and every piece draws its edge.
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
      context.dependOnInheritedWidgetOfExactType<_BacklitScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final contrast = MediaQuery.maybeHighContrastOf(context) ?? false;
    final data = contrast ? backlitStrong(this.data) : this.data;
    final colors = data.colors;
    final themed = _BacklitScope(
      theme: this,
      data: data,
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
  const _BacklitScope({
    required this.theme,
    required this.data,
    required super.child,
  });

  final BacklitTheme theme;
  final BacklitThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      BacklitTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_BacklitScope old) => data != old.data;
}
