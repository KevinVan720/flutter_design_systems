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
import 'strong.dart';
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
  }) : glyphs = glyphs ?? auroraGlyphs;

  /// The dark look, where the colours are light.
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
    AuroraStyle? floatingActionButtonStyle,
    AuroraStyle? linkStyle,
    AuroraStyle? toggleGroupStyle,
    AuroraStyle? toolbarStyle,
    AuroraStyle? appBarStyle,
    AuroraStyle? paginationStyle,
    AuroraStyle? pageDotsStyle,
    AuroraStyle? stepProgressStyle,
    AuroraStyle? tooltipStyle,
    AuroraStyle? popoverStyle,
    AuroraStyle? sheetStyle,
    AuroraStyle? bannerStyle,
    AuroraStyle? commandPaletteStyle,
    AuroraStyle? calendarStyle,
    AuroraStyle? pickerStyle,
    AuroraStyle? ratingStyle,
    AuroraStyle? fileUploadStyle,
    AuroraStyle? disclosureStyle,
    AuroraStyle? listGroupStyle,
    AuroraStyle? sectionHeaderStyle,
    AuroraStyle? badgeStyle,
    AuroraStyle? tagStyle,
    AuroraStyle? mediaStyle,
    AuroraStyle? descriptionListStyle,
    AuroraStyle? timelineStyle,
    AuroraStyle? tableStyle,
    AuroraStyle? dataTableStyle,
    AuroraStyle? treeStyle,
    AuroraStyle? reorderableListStyle,
    AuroraStyle? swipeActionsStyle,
    AuroraStyle? refreshIndicatorStyle,
    AuroraStyle? scrollAreaStyle,
    AuroraStyle? splitViewStyle,
    AuroraStyle? carouselStyle,
    AuroraStyle? chatBubbleStyle,
    AuroraStyle? statusViewStyle,
    AuroraStyle? skeletonStyle,
    AuroraStyle? meterStyle,
    AuroraStyle? chartStyle,
    AuroraStyle? statStyle,
    AuroraStyle? swapStyle,
    AuroraStyle? animatedRowsStyle,
    AuroraStyle? counterStyle,
    AuroraStyle? arrivingTextStyle,
    AuroraStyle? followEndStyle,
    AuroraStyle? workMarkStyle,
    AuroraStyle? codeBlockStyle,
    AuroraStyle? soundBarsStyle,
    AuroraStyle? confirmStyle,
    AuroraStyle? mentionsStyle,
    AuroraStyle? imageViewerStyle,
    AuroraStyle? boardStyle,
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

  /// The light look: the colours lie on white as pigment.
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
    AuroraStyle? floatingActionButtonStyle,
    AuroraStyle? linkStyle,
    AuroraStyle? toggleGroupStyle,
    AuroraStyle? toolbarStyle,
    AuroraStyle? appBarStyle,
    AuroraStyle? paginationStyle,
    AuroraStyle? pageDotsStyle,
    AuroraStyle? stepProgressStyle,
    AuroraStyle? tooltipStyle,
    AuroraStyle? popoverStyle,
    AuroraStyle? sheetStyle,
    AuroraStyle? bannerStyle,
    AuroraStyle? commandPaletteStyle,
    AuroraStyle? calendarStyle,
    AuroraStyle? pickerStyle,
    AuroraStyle? ratingStyle,
    AuroraStyle? fileUploadStyle,
    AuroraStyle? disclosureStyle,
    AuroraStyle? listGroupStyle,
    AuroraStyle? sectionHeaderStyle,
    AuroraStyle? badgeStyle,
    AuroraStyle? tagStyle,
    AuroraStyle? mediaStyle,
    AuroraStyle? descriptionListStyle,
    AuroraStyle? timelineStyle,
    AuroraStyle? tableStyle,
    AuroraStyle? dataTableStyle,
    AuroraStyle? treeStyle,
    AuroraStyle? reorderableListStyle,
    AuroraStyle? swipeActionsStyle,
    AuroraStyle? refreshIndicatorStyle,
    AuroraStyle? scrollAreaStyle,
    AuroraStyle? splitViewStyle,
    AuroraStyle? carouselStyle,
    AuroraStyle? chatBubbleStyle,
    AuroraStyle? statusViewStyle,
    AuroraStyle? skeletonStyle,
    AuroraStyle? meterStyle,
    AuroraStyle? chartStyle,
    AuroraStyle? statStyle,
    AuroraStyle? swapStyle,
    AuroraStyle? animatedRowsStyle,
    AuroraStyle? counterStyle,
    AuroraStyle? arrivingTextStyle,
    AuroraStyle? followEndStyle,
    AuroraStyle? workMarkStyle,
    AuroraStyle? codeBlockStyle,
    AuroraStyle? soundBarsStyle,
    AuroraStyle? confirmStyle,
    AuroraStyle? mentionsStyle,
    AuroraStyle? imageViewerStyle,
    AuroraStyle? boardStyle,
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
  final AuroraColors colors;

  /// The type.
  final AuroraTextTheme textTheme;

  /// The eight colours that live in every edge.
  final AuroraLights lights;

  /// What the light does; a value left null is [AuroraEffects.full]'s.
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

  /// How every [AuroraSwap] moves: its [RawStyle.motion].
  final AuroraStyle? swapStyle;

  /// How the rows of every [AuroraAnimatedRows] move: its [RawStyle.motion].
  final AuroraStyle? animatedRowsStyle;

  /// How the digits of every [AuroraCounter] move: its [RawStyle.motion].
  final AuroraStyle? counterStyle;

  /// Every [AuroraArrivingText]'s look.
  final AuroraStyle? arrivingTextStyle;

  /// The look of every [AuroraFollowEnd]'s button.
  final AuroraStyle? followEndStyle;

  /// Every [AuroraWorkMark]'s look.
  final AuroraStyle? workMarkStyle;

  /// Every [AuroraCodeBlock]'s look.
  final AuroraStyle? codeBlockStyle;

  /// Every [AuroraSoundBars]' look.
  final AuroraStyle? soundBarsStyle;

  /// Every [AuroraSlideToConfirm]'s and [AuroraHoldToConfirm]'s look.
  final AuroraStyle? confirmStyle;

  /// The list of every [AuroraMentions], over [menuStyle], and its pieces'
  /// light.
  final AuroraStyle? mentionsStyle;

  /// The buttons of every image viewer ([showAuroraImageViewer]).
  final AuroraStyle? imageViewerStyle;

  /// The cards of every [AuroraBoard].
  final AuroraStyle? boardStyle;

  /// Every [AuroraDisclosure]'s and [AuroraAccordion]'s look.
  final AuroraStyle? disclosureStyle;

  /// Every [AuroraListGroup]'s look.
  final AuroraStyle? listGroupStyle;

  /// Every [AuroraSectionHeader]'s words.
  final AuroraStyle? sectionHeaderStyle;

  /// Every [AuroraBadge]'s look.
  final AuroraStyle? badgeStyle;

  /// Every [AuroraTag]'s look.
  final AuroraStyle? tagStyle;

  /// Every [AuroraMedia]'s frame.
  final AuroraStyle? mediaStyle;

  /// Every [AuroraDescriptionList]'s words.
  final AuroraStyle? descriptionListStyle;

  /// Every [AuroraTimeline]'s look.
  final AuroraStyle? timelineStyle;

  /// Every [AuroraTable]'s look.
  final AuroraStyle? tableStyle;

  /// Every [AuroraDataTable]'s look.
  final AuroraStyle? dataTableStyle;

  /// Every [AuroraTree]'s rows.
  final AuroraStyle? treeStyle;

  /// Every [AuroraReorderableList]'s look.
  final AuroraStyle? reorderableListStyle;

  /// Every [AuroraSwipeActions]' look.
  final AuroraStyle? swipeActionsStyle;

  /// Every [AuroraRefreshIndicator]'s look.
  final AuroraStyle? refreshIndicatorStyle;

  /// Every [AuroraScrollArea]'s bar.
  final AuroraStyle? scrollAreaStyle;

  /// Every [AuroraSplitView]'s divider.
  final AuroraStyle? splitViewStyle;

  /// Every [AuroraCarousel]'s look.
  final AuroraStyle? carouselStyle;

  /// Every [AuroraChatBubble]'s look.
  final AuroraStyle? chatBubbleStyle;

  /// Every [AuroraStatusView]'s look.
  final AuroraStyle? statusViewStyle;

  /// Every [AuroraSkeleton]'s look.
  final AuroraStyle? skeletonStyle;

  /// Every [AuroraMeter]'s look.
  final AuroraStyle? meterStyle;

  /// Every chart's look, and an [AuroraGauge]'s, an [AuroraHeatmap]'s and
  /// an [AuroraSparkline]'s.
  final AuroraStyle? chartStyle;

  /// Every [AuroraStat]'s look.
  final AuroraStyle? statStyle;

  /// Every [AuroraFloatingActionButton]'s look.
  final AuroraStyle? floatingActionButtonStyle;

  /// Every [AuroraLink]'s and [AuroraBreadcrumb]'s words.
  final AuroraStyle? linkStyle;

  /// Every [AuroraToggleGroup]'s look.
  final AuroraStyle? toggleGroupStyle;

  /// Every [AuroraToolbar]'s bar.
  final AuroraStyle? toolbarStyle;

  /// Every [AuroraAppBar]'s bar.
  final AuroraStyle? appBarStyle;

  /// Every [AuroraPagination]'s look.
  final AuroraStyle? paginationStyle;

  /// Every [AuroraPageDots]' look.
  final AuroraStyle? pageDotsStyle;

  /// Every [AuroraStepProgress]' look.
  final AuroraStyle? stepProgressStyle;

  /// Every [AuroraTooltip]'s look.
  final AuroraStyle? tooltipStyle;

  /// Every [AuroraPopover]'s, [AuroraHoverCard]'s and [AuroraTour]'s
  /// card.
  final AuroraStyle? popoverStyle;

  /// Every sheet's look: an [AuroraSheet]'s, an [AuroraSideSheet]'s and an
  /// [AuroraActionSheet]'s.
  final AuroraStyle? sheetStyle;

  /// Every [AuroraBanner]'s look.
  final AuroraStyle? bannerStyle;

  /// Every [AuroraCommandPalette]'s look.
  final AuroraStyle? commandPaletteStyle;

  /// Every [AuroraCalendar]'s look, in the date pickers too.
  final AuroraStyle? calendarStyle;

  /// Every [AuroraRulerPicker]'s, [AuroraDialPicker]'s and
  /// [AuroraWheelPicker]'s look.
  final AuroraStyle? pickerStyle;

  /// Every [AuroraRating]'s look.
  final AuroraStyle? ratingStyle;

  /// Every [AuroraFileUpload]'s look.
  final AuroraStyle? fileUploadStyle;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// A copy with the values given changed. New [colors] with no [textTheme]
  /// recolour the text and keep its sizes, weights and typeface.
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
    AuroraStyle? floatingActionButtonStyle,
    AuroraStyle? linkStyle,
    AuroraStyle? toggleGroupStyle,
    AuroraStyle? toolbarStyle,
    AuroraStyle? appBarStyle,
    AuroraStyle? paginationStyle,
    AuroraStyle? pageDotsStyle,
    AuroraStyle? stepProgressStyle,
    AuroraStyle? tooltipStyle,
    AuroraStyle? popoverStyle,
    AuroraStyle? sheetStyle,
    AuroraStyle? bannerStyle,
    AuroraStyle? commandPaletteStyle,
    AuroraStyle? calendarStyle,
    AuroraStyle? pickerStyle,
    AuroraStyle? ratingStyle,
    AuroraStyle? fileUploadStyle,
    AuroraStyle? disclosureStyle,
    AuroraStyle? listGroupStyle,
    AuroraStyle? sectionHeaderStyle,
    AuroraStyle? badgeStyle,
    AuroraStyle? tagStyle,
    AuroraStyle? mediaStyle,
    AuroraStyle? descriptionListStyle,
    AuroraStyle? timelineStyle,
    AuroraStyle? tableStyle,
    AuroraStyle? dataTableStyle,
    AuroraStyle? treeStyle,
    AuroraStyle? reorderableListStyle,
    AuroraStyle? swipeActionsStyle,
    AuroraStyle? refreshIndicatorStyle,
    AuroraStyle? scrollAreaStyle,
    AuroraStyle? splitViewStyle,
    AuroraStyle? carouselStyle,
    AuroraStyle? chatBubbleStyle,
    AuroraStyle? statusViewStyle,
    AuroraStyle? skeletonStyle,
    AuroraStyle? meterStyle,
    AuroraStyle? chartStyle,
    AuroraStyle? statStyle,
    AuroraStyle? swapStyle,
    AuroraStyle? animatedRowsStyle,
    AuroraStyle? counterStyle,
    AuroraStyle? arrivingTextStyle,
    AuroraStyle? followEndStyle,
    AuroraStyle? workMarkStyle,
    AuroraStyle? codeBlockStyle,
    AuroraStyle? soundBarsStyle,
    AuroraStyle? confirmStyle,
    AuroraStyle? mentionsStyle,
    AuroraStyle? imageViewerStyle,
    AuroraStyle? boardStyle,
  }) => AuroraThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : auroraRecolored(this.textTheme, this.colors, colors)),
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

  /// Between [a] and [b] by [t]: colours, type, the light and the parts' styles
  /// blend; the glyphs switch at the middle.
  static AuroraThemeData lerp(AuroraThemeData a, AuroraThemeData b, double t) {
    if (identical(a, b)) return a;
    AuroraStyle? s(AuroraStyle? x, AuroraStyle? y) => RawStyle.lerp(x, y, t);
    return AuroraThemeData(
      colors: AuroraColors.lerp(a.colors, b.colors, t),
      textTheme: AuroraTextTheme.lerp(a.textTheme, b.textTheme, t),
      lights: AuroraLights.lerp(a.lights, b.lights, t),
      effects: AuroraEffects.lerp(a.effects, b.effects, t),
      glyphs: t < 0.5 ? a.glyphs : b.glyphs,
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
    );
  }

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
  /// RawTapTargetScope(targets: RawTapTargets.material, child: AuroraApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.cupertino;

  static final AuroraThemeData _fallback = AuroraThemeData.dark();

  /// The theme above [context], or the dark one when there is none.
  static AuroraThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static AuroraThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AuroraScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? auroraStrong(this.data)
        : this.data;
    final colors = data.colors;
    final themed = _AuroraScope(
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
    properties.add(DiagnosticsProperty<AuroraThemeData>('data', data));
  }
}

class _AuroraScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _AuroraScope({
    required this.theme,
    required this.data,
    required super.child,
  });

  final AuroraTheme theme;

  // The theme's own, or its stronger form.
  final AuroraThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AuroraTheme(data: theme.data, child: child);

  @override
  bool updateShouldNotify(_AuroraScope old) => data != old.data;
}
