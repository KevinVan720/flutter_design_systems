import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../parts/action_bar.dart';
import '../parts/action_sheet.dart';
import '../parts/alert.dart';
import '../parts/animated_rows.dart';
import '../parts/arriving_text.dart';
import '../parts/avatar.dart';
import '../parts/badge.dart';
import '../parts/board.dart';
import '../parts/breadcrumb.dart';
import '../parts/button.dart';
import '../parts/calendar.dart';
import '../parts/card.dart';
import '../parts/carousel.dart';
import '../parts/charts.dart';
import '../parts/chat_bubble.dart';
import '../parts/choices.dart';
import '../parts/code_block.dart';
import '../parts/collapse.dart';
import '../parts/color_picker.dart';
import '../parts/confirm.dart';
import '../parts/counter.dart';
import '../parts/descriptions.dart';
import '../parts/divider.dart';
import '../parts/drawer.dart';
import '../parts/dropdown.dart';
import '../parts/empty.dart';
import '../parts/float_button.dart';
import '../parts/follow_end.dart';
import '../parts/image.dart';
import '../parts/input.dart';
import '../parts/layout.dart';
import '../parts/link.dart';
import '../parts/list.dart';
import '../parts/menu.dart';
import '../parts/message.dart';
import '../parts/meter.dart';
import '../parts/modal.dart';
import '../parts/nav_bar.dart';
import '../parts/pagination.dart';
import '../parts/picker.dart';
import '../parts/popover.dart';
import '../parts/popup.dart';
import '../parts/progress.dart';
import '../parts/rate.dart';
import '../parts/refresh_indicator.dart';
import '../parts/reorderable_list.dart';
import '../parts/result.dart';
import '../parts/scroll_area.dart';
import '../parts/segmented.dart';
import '../parts/select.dart';
import '../parts/sender.dart';
import '../parts/skeleton.dart';
import '../parts/slider.dart';
import '../parts/sound_bars.dart';
import '../parts/sparkline.dart';
import '../parts/spin.dart';
import '../parts/splitter.dart';
import '../parts/statistic.dart';
import '../parts/steps.dart';
import '../parts/swap.dart';
import '../parts/swipe_action.dart';
import '../parts/tab_bar.dart';
import '../parts/table.dart';
import '../parts/tabs.dart';
import '../parts/tag.dart';
import '../parts/timeline.dart';
import '../parts/toolbar.dart';
import '../parts/tooltip.dart';
import '../parts/tree.dart';
import '../parts/upload.dart';
import '../parts/value_pickers.dart';
import '../parts/work_mark.dart';
import 'colors.dart';
import 'metrics.dart';
import 'resolve.dart';
import 'shape.dart';
import 'style.dart';
import 'text_theme.dart';
import 'tokens.dart';

/// Ant Design's theme: the [tokens] its parts are drawn from, once for a
/// computer and once for a phone, and one look for each kind of part.
///
/// Everything follows from a few values:
///
/// ```dart
/// AntApp(
///   theme: AntThemeData.light(
///     primary: AntHue.purple.color,
///     borderRadius: 4,
///     density: AntDensity.compact,
///   ),
///   home: const Films(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class AntThemeData with Diagnosticable {
  /// Every value given.
  AntThemeData({
    required this.desktop,
    required this.mobile,
    this.formFactor,
    RawGlyphs? glyphs,
    this.buttonStyle,
    this.inputStyle,
    this.selectStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.segmentedStyle,
    this.tabsStyle,
    this.menuStyle,
    this.dropdownStyle,
    this.modalStyle,
    this.cardStyle,
    this.listStyle,
    this.listItemStyle,
    this.tagStyle,
    this.badgeStyle,
    this.messageStyle,
    this.spinStyle,
    this.tabBarStyle,
    this.navBarStyle,
    this.popupStyle,
    this.actionSheetStyle,
    this.pickerStyle,
    this.swipeActionStyle,
    this.linkStyle,
    this.dividerStyle,
    this.avatarStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.alertStyle,
    this.progressStyle,
    this.skeletonStyle,
    this.emptyStyle,
    this.resultStyle,
    this.breadcrumbStyle,
    this.collapseStyle,
    this.descriptionsStyle,
    this.calendarStyle,
    this.sliderStyle,
    this.rateStyle,
    this.stepsStyle,
    this.timelineStyle,
    this.paginationStyle,
    this.pageIndicatorStyle,
    this.statisticStyle,
    this.tableStyle,
    this.treeStyle,
    this.drawerStyle,
    this.splitterStyle,
    this.floatButtonStyle,
    this.layoutStyle,
    this.siderStyle,
    this.reorderableListStyle,
    this.boardStyle,
    this.carouselStyle,
    this.refreshIndicatorStyle,
    this.animatedRowsStyle,
    this.swapStyle,
    this.counterStyle,
    this.toolbarStyle,
    this.scrollAreaStyle,
    this.imageStyle,
    this.uploadStyle,
    this.colorPickerStyle,
    this.chartStyle,
    this.sparklineStyle,
    this.chatBubbleStyle,
    this.senderStyle,
    this.arrivingTextStyle,
    this.followEndStyle,
    this.workMarkStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.actionBarStyle,
    this.confirmStyle,
    this.valuePickerStyle,
    this.meterStyle,
  }) : glyphs = glyphs ?? antGlyphs;

  /// The light look.
  ///
  /// All tones of [primary], and of what went well ([success]), needs care
  /// ([warning]) or went wrong ([error]), are computed from the colour given.
  /// [fontSize] is the size of words, [borderRadius] a button's corner and
  /// [controlHeight] its height on a computer; the others follow.
  ///
  /// A window under 600 wide shows the phone's parts, and one from there the
  /// computer's; [formFactor] fixes one of them. [density] is for the
  /// computer's.
  factory AntThemeData.light({
    Color primary = AntColors.daybreak,
    Color? success,
    Color? warning,
    Color? error,
    RawTypeface typeface = AntTextTheme.systemTypeface,
    RawTypeface codeTypeface = AntTextTheme.systemTypeface,
    double fontSize = 14,
    double borderRadius = 6,
    double controlHeight = 32,
    AntDensity density = AntDensity.standard,
    AntFormFactor? formFactor,
    RawGlyphs? glyphs,
    AntStyle? buttonStyle,
    AntStyle? inputStyle,
    AntStyle? selectStyle,
    AntStyle? checkboxStyle,
    AntStyle? radioStyle,
    AntStyle? switchStyle,
    AntStyle? segmentedStyle,
    AntStyle? tabsStyle,
    AntStyle? menuStyle,
    AntStyle? dropdownStyle,
    AntStyle? modalStyle,
    AntStyle? cardStyle,
    AntStyle? listStyle,
    AntStyle? listItemStyle,
    AntStyle? tagStyle,
    AntStyle? badgeStyle,
    AntStyle? messageStyle,
    AntStyle? spinStyle,
    AntStyle? tabBarStyle,
    AntStyle? navBarStyle,
    AntStyle? popupStyle,
    AntStyle? actionSheetStyle,
    AntStyle? pickerStyle,
    AntStyle? swipeActionStyle,
    AntStyle? linkStyle,
    AntStyle? dividerStyle,
    AntStyle? avatarStyle,
    AntStyle? tooltipStyle,
    AntStyle? popoverStyle,
    AntStyle? alertStyle,
    AntStyle? progressStyle,
    AntStyle? skeletonStyle,
    AntStyle? emptyStyle,
    AntStyle? resultStyle,
    AntStyle? breadcrumbStyle,
    AntStyle? collapseStyle,
    AntStyle? descriptionsStyle,
    AntStyle? calendarStyle,
    AntStyle? sliderStyle,
    AntStyle? rateStyle,
    AntStyle? stepsStyle,
    AntStyle? timelineStyle,
    AntStyle? paginationStyle,
    AntStyle? pageIndicatorStyle,
    AntStyle? statisticStyle,
    AntStyle? tableStyle,
    AntStyle? treeStyle,
    AntStyle? drawerStyle,
    AntStyle? splitterStyle,
    AntStyle? floatButtonStyle,
    AntStyle? layoutStyle,
    AntStyle? siderStyle,
    AntStyle? reorderableListStyle,
    AntStyle? boardStyle,
    AntStyle? carouselStyle,
    AntStyle? refreshIndicatorStyle,
    AntStyle? animatedRowsStyle,
    AntStyle? swapStyle,
    AntStyle? counterStyle,
    AntStyle? toolbarStyle,
    AntStyle? scrollAreaStyle,
    AntStyle? imageStyle,
    AntStyle? uploadStyle,
    AntStyle? colorPickerStyle,
    AntStyle? chartStyle,
    AntStyle? sparklineStyle,
    AntStyle? chatBubbleStyle,
    AntStyle? senderStyle,
    AntStyle? arrivingTextStyle,
    AntStyle? followEndStyle,
    AntStyle? workMarkStyle,
    AntStyle? codeBlockStyle,
    AntStyle? soundBarsStyle,
    AntStyle? actionBarStyle,
    AntStyle? confirmStyle,
    AntStyle? valuePickerStyle,
    AntStyle? meterStyle,
  }) => AntThemeData(
    desktop: _desktop(
      dark: false,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
      typeface: typeface,
      codeTypeface: codeTypeface,
      fontSize: fontSize,
      borderRadius: borderRadius,
      controlHeight: controlHeight,
      density: density,
    ),
    mobile: _mobile(
      dark: false,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
      typeface: typeface,
      codeTypeface: codeTypeface,
      fontSize: fontSize,
      borderRadius: borderRadius,
    ),
    formFactor: formFactor,
    glyphs: glyphs,
    buttonStyle: buttonStyle,
    inputStyle: inputStyle,
    selectStyle: selectStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    segmentedStyle: segmentedStyle,
    tabsStyle: tabsStyle,
    menuStyle: menuStyle,
    dropdownStyle: dropdownStyle,
    modalStyle: modalStyle,
    cardStyle: cardStyle,
    listStyle: listStyle,
    listItemStyle: listItemStyle,
    tagStyle: tagStyle,
    badgeStyle: badgeStyle,
    messageStyle: messageStyle,
    spinStyle: spinStyle,
    tabBarStyle: tabBarStyle,
    navBarStyle: navBarStyle,
    popupStyle: popupStyle,
    actionSheetStyle: actionSheetStyle,
    pickerStyle: pickerStyle,
    swipeActionStyle: swipeActionStyle,
    linkStyle: linkStyle,
    dividerStyle: dividerStyle,
    avatarStyle: avatarStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    alertStyle: alertStyle,
    progressStyle: progressStyle,
    skeletonStyle: skeletonStyle,
    emptyStyle: emptyStyle,
    resultStyle: resultStyle,
    breadcrumbStyle: breadcrumbStyle,
    collapseStyle: collapseStyle,
    descriptionsStyle: descriptionsStyle,
    calendarStyle: calendarStyle,
    sliderStyle: sliderStyle,
    rateStyle: rateStyle,
    stepsStyle: stepsStyle,
    timelineStyle: timelineStyle,
    paginationStyle: paginationStyle,
    pageIndicatorStyle: pageIndicatorStyle,
    statisticStyle: statisticStyle,
    tableStyle: tableStyle,
    treeStyle: treeStyle,
    drawerStyle: drawerStyle,
    splitterStyle: splitterStyle,
    floatButtonStyle: floatButtonStyle,
    layoutStyle: layoutStyle,
    siderStyle: siderStyle,
    reorderableListStyle: reorderableListStyle,
    boardStyle: boardStyle,
    carouselStyle: carouselStyle,
    refreshIndicatorStyle: refreshIndicatorStyle,
    animatedRowsStyle: animatedRowsStyle,
    swapStyle: swapStyle,
    counterStyle: counterStyle,
    toolbarStyle: toolbarStyle,
    scrollAreaStyle: scrollAreaStyle,
    imageStyle: imageStyle,
    uploadStyle: uploadStyle,
    colorPickerStyle: colorPickerStyle,
    chartStyle: chartStyle,
    sparklineStyle: sparklineStyle,
    chatBubbleStyle: chatBubbleStyle,
    senderStyle: senderStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    actionBarStyle: actionBarStyle,
    confirmStyle: confirmStyle,
    valuePickerStyle: valuePickerStyle,
    meterStyle: meterStyle,
  );

  /// The dark look, with the same values to give as [AntThemeData.light].
  factory AntThemeData.dark({
    Color primary = AntColors.daybreak,
    Color? success,
    Color? warning,
    Color? error,
    RawTypeface typeface = AntTextTheme.systemTypeface,
    RawTypeface codeTypeface = AntTextTheme.systemTypeface,
    double fontSize = 14,
    double borderRadius = 6,
    double controlHeight = 32,
    AntDensity density = AntDensity.standard,
    AntFormFactor? formFactor,
    RawGlyphs? glyphs,
    AntStyle? buttonStyle,
    AntStyle? inputStyle,
    AntStyle? selectStyle,
    AntStyle? checkboxStyle,
    AntStyle? radioStyle,
    AntStyle? switchStyle,
    AntStyle? segmentedStyle,
    AntStyle? tabsStyle,
    AntStyle? menuStyle,
    AntStyle? dropdownStyle,
    AntStyle? modalStyle,
    AntStyle? cardStyle,
    AntStyle? listStyle,
    AntStyle? listItemStyle,
    AntStyle? tagStyle,
    AntStyle? badgeStyle,
    AntStyle? messageStyle,
    AntStyle? spinStyle,
    AntStyle? tabBarStyle,
    AntStyle? navBarStyle,
    AntStyle? popupStyle,
    AntStyle? actionSheetStyle,
    AntStyle? pickerStyle,
    AntStyle? swipeActionStyle,
    AntStyle? linkStyle,
    AntStyle? dividerStyle,
    AntStyle? avatarStyle,
    AntStyle? tooltipStyle,
    AntStyle? popoverStyle,
    AntStyle? alertStyle,
    AntStyle? progressStyle,
    AntStyle? skeletonStyle,
    AntStyle? emptyStyle,
    AntStyle? resultStyle,
    AntStyle? breadcrumbStyle,
    AntStyle? collapseStyle,
    AntStyle? descriptionsStyle,
    AntStyle? calendarStyle,
    AntStyle? sliderStyle,
    AntStyle? rateStyle,
    AntStyle? stepsStyle,
    AntStyle? timelineStyle,
    AntStyle? paginationStyle,
    AntStyle? pageIndicatorStyle,
    AntStyle? statisticStyle,
    AntStyle? tableStyle,
    AntStyle? treeStyle,
    AntStyle? drawerStyle,
    AntStyle? splitterStyle,
    AntStyle? floatButtonStyle,
    AntStyle? layoutStyle,
    AntStyle? siderStyle,
    AntStyle? reorderableListStyle,
    AntStyle? boardStyle,
    AntStyle? carouselStyle,
    AntStyle? refreshIndicatorStyle,
    AntStyle? animatedRowsStyle,
    AntStyle? swapStyle,
    AntStyle? counterStyle,
    AntStyle? toolbarStyle,
    AntStyle? scrollAreaStyle,
    AntStyle? imageStyle,
    AntStyle? uploadStyle,
    AntStyle? colorPickerStyle,
    AntStyle? chartStyle,
    AntStyle? sparklineStyle,
    AntStyle? chatBubbleStyle,
    AntStyle? senderStyle,
    AntStyle? arrivingTextStyle,
    AntStyle? followEndStyle,
    AntStyle? workMarkStyle,
    AntStyle? codeBlockStyle,
    AntStyle? soundBarsStyle,
    AntStyle? actionBarStyle,
    AntStyle? confirmStyle,
    AntStyle? valuePickerStyle,
    AntStyle? meterStyle,
  }) => AntThemeData(
    desktop: _desktop(
      dark: true,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
      typeface: typeface,
      codeTypeface: codeTypeface,
      fontSize: fontSize,
      borderRadius: borderRadius,
      controlHeight: controlHeight,
      density: density,
    ),
    mobile: _mobile(
      dark: true,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
      typeface: typeface,
      codeTypeface: codeTypeface,
      fontSize: fontSize,
      borderRadius: borderRadius,
    ),
    formFactor: formFactor,
    glyphs: glyphs,
    buttonStyle: buttonStyle,
    inputStyle: inputStyle,
    selectStyle: selectStyle,
    checkboxStyle: checkboxStyle,
    radioStyle: radioStyle,
    switchStyle: switchStyle,
    segmentedStyle: segmentedStyle,
    tabsStyle: tabsStyle,
    menuStyle: menuStyle,
    dropdownStyle: dropdownStyle,
    modalStyle: modalStyle,
    cardStyle: cardStyle,
    listStyle: listStyle,
    listItemStyle: listItemStyle,
    tagStyle: tagStyle,
    badgeStyle: badgeStyle,
    messageStyle: messageStyle,
    spinStyle: spinStyle,
    tabBarStyle: tabBarStyle,
    navBarStyle: navBarStyle,
    popupStyle: popupStyle,
    actionSheetStyle: actionSheetStyle,
    pickerStyle: pickerStyle,
    swipeActionStyle: swipeActionStyle,
    linkStyle: linkStyle,
    dividerStyle: dividerStyle,
    avatarStyle: avatarStyle,
    tooltipStyle: tooltipStyle,
    popoverStyle: popoverStyle,
    alertStyle: alertStyle,
    progressStyle: progressStyle,
    skeletonStyle: skeletonStyle,
    emptyStyle: emptyStyle,
    resultStyle: resultStyle,
    breadcrumbStyle: breadcrumbStyle,
    collapseStyle: collapseStyle,
    descriptionsStyle: descriptionsStyle,
    calendarStyle: calendarStyle,
    sliderStyle: sliderStyle,
    rateStyle: rateStyle,
    stepsStyle: stepsStyle,
    timelineStyle: timelineStyle,
    paginationStyle: paginationStyle,
    pageIndicatorStyle: pageIndicatorStyle,
    statisticStyle: statisticStyle,
    tableStyle: tableStyle,
    treeStyle: treeStyle,
    drawerStyle: drawerStyle,
    splitterStyle: splitterStyle,
    floatButtonStyle: floatButtonStyle,
    layoutStyle: layoutStyle,
    siderStyle: siderStyle,
    reorderableListStyle: reorderableListStyle,
    boardStyle: boardStyle,
    carouselStyle: carouselStyle,
    refreshIndicatorStyle: refreshIndicatorStyle,
    animatedRowsStyle: animatedRowsStyle,
    swapStyle: swapStyle,
    counterStyle: counterStyle,
    toolbarStyle: toolbarStyle,
    scrollAreaStyle: scrollAreaStyle,
    imageStyle: imageStyle,
    uploadStyle: uploadStyle,
    colorPickerStyle: colorPickerStyle,
    chartStyle: chartStyle,
    sparklineStyle: sparklineStyle,
    chatBubbleStyle: chatBubbleStyle,
    senderStyle: senderStyle,
    arrivingTextStyle: arrivingTextStyle,
    followEndStyle: followEndStyle,
    workMarkStyle: workMarkStyle,
    codeBlockStyle: codeBlockStyle,
    soundBarsStyle: soundBarsStyle,
    actionBarStyle: actionBarStyle,
    confirmStyle: confirmStyle,
    valuePickerStyle: valuePickerStyle,
    meterStyle: meterStyle,
  );

  static AntTokens _desktop({
    required bool dark,
    required Color primary,
    required Color? success,
    required Color? warning,
    required Color? error,
    required RawTypeface typeface,
    required RawTypeface codeTypeface,
    required double fontSize,
    required double borderRadius,
    required double controlHeight,
    required AntDensity density,
  }) {
    final colors = AntColors.desktop(
      dark: dark,
      primary: primary,
      info: primary,
      success: success ?? const Color(0xFF52C41A),
      warning: warning ?? const Color(0xFFFAAD14),
      error: error ?? const Color(0xFFFF4D4F),
    );
    return AntTokens(
      colors: colors,
      textTheme: AntTextTheme.desktop(
        colors,
        fontSize: fontSize,
        density: density,
        typeface: typeface,
        codeTypeface: codeTypeface,
      ),
      metrics: AntMetrics.desktop(
        controlHeight: controlHeight,
        density: density,
      ),
      corners: AntCorners.desktop(borderRadius),
    );
  }

  static AntTokens _mobile({
    required bool dark,
    required Color primary,
    required Color? success,
    required Color? warning,
    required Color? error,
    required RawTypeface typeface,
    required RawTypeface codeTypeface,
    required double fontSize,
    required double borderRadius,
  }) {
    final colors = AntColors.mobile(
      dark: dark,
      primary: primary,
      success: success,
      warning: warning,
      error: error,
    );
    return AntTokens(
      colors: colors,
      textTheme: AntTextTheme.mobile(
        colors,
        fontSize: fontSize,
        typeface: typeface,
        codeTypeface: codeTypeface,
      ),
      metrics: AntMetrics.mobile,
      corners: AntCorners.mobile(borderRadius),
    );
  }

  /// What the computer's parts are drawn from.
  final AntTokens desktop;

  /// What the phone's parts are drawn from.
  final AntTokens mobile;

  /// Whose parts show; by the window's width when null.
  final AntFormFactor? formFactor;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [AntButton]'s look.
  final AntStyle? buttonStyle;

  /// Every [AntInput]'s and [AntSearch]'s look.
  final AntStyle? inputStyle;

  /// Every [AntSelect]'s look.
  final AntStyle? selectStyle;

  /// Every [AntCheckbox]'s look.
  final AntStyle? checkboxStyle;

  /// Every [AntRadio]'s look.
  final AntStyle? radioStyle;

  /// Every [AntSwitch]'s look.
  final AntStyle? switchStyle;

  /// Every [AntSegmented]'s look.
  final AntStyle? segmentedStyle;

  /// Every [AntTabs]'s look.
  final AntStyle? tabsStyle;

  /// Every [AntMenu]'s look.
  final AntStyle? menuStyle;

  /// Every list's that opens over the page: an [AntDropdown]'s, an [AntSelect]'s look.
  final AntStyle? dropdownStyle;

  /// Every [AntModal]'s look.
  final AntStyle? modalStyle;

  /// Every [AntCard]'s look.
  final AntStyle? cardStyle;

  /// Every [AntList]'s look.
  final AntStyle? listStyle;

  /// Every [AntListItem]'s look.
  final AntStyle? listItemStyle;

  /// Every [AntTag]'s look.
  final AntStyle? tagStyle;

  /// Every [AntBadge]'s look.
  final AntStyle? badgeStyle;

  /// Every message's that [showAntMessage] shows look.
  final AntStyle? messageStyle;

  /// Every [AntSpin]'s look.
  final AntStyle? spinStyle;

  /// Every [AntTabBar]'s look.
  final AntStyle? tabBarStyle;

  /// Every [AntNavBar]'s look.
  final AntStyle? navBarStyle;

  /// Every [AntPopup]'s look.
  final AntStyle? popupStyle;

  /// Every [AntActionSheet]'s look.
  final AntStyle? actionSheetStyle;

  /// Every [AntPicker]'s look.
  final AntStyle? pickerStyle;

  /// Every action's behind an [AntSwipeAction] look.
  final AntStyle? swipeActionStyle;

  /// Every [AntLink]'s look.
  final AntStyle? linkStyle;

  /// Every [AntDivider]'s look.
  final AntStyle? dividerStyle;

  /// Every [AntAvatar]'s look.
  final AntStyle? avatarStyle;

  /// Every [AntTooltip]'s look.
  final AntStyle? tooltipStyle;

  /// Every [AntPopover]'s look.
  final AntStyle? popoverStyle;

  /// Every [AntAlert]'s look.
  final AntStyle? alertStyle;

  /// Every [AntProgress]'s look.
  final AntStyle? progressStyle;

  /// Every [AntSkeleton]'s look.
  final AntStyle? skeletonStyle;

  /// Every [AntEmpty]'s look.
  final AntStyle? emptyStyle;

  /// Every [AntResult]'s look.
  final AntStyle? resultStyle;

  /// Every [AntBreadcrumb]'s steps look.
  final AntStyle? breadcrumbStyle;

  /// Every [AntCollapse]'s look.
  final AntStyle? collapseStyle;

  /// Every [AntDescriptions]' look.
  final AntStyle? descriptionsStyle;

  /// Every [AntCalendar]'s look.
  final AntStyle? calendarStyle;

  /// Every [AntSlider]'s and [AntRangeSlider]'s look.
  final AntStyle? sliderStyle;

  /// Every [AntRate]'s look.
  final AntStyle? rateStyle;

  /// Every [AntSteps]' look.
  final AntStyle? stepsStyle;

  /// Every [AntTimeline]'s look.
  final AntStyle? timelineStyle;

  /// Every [AntPagination]'s look.
  final AntStyle? paginationStyle;

  /// Every [AntPageIndicator]'s look.
  final AntStyle? pageIndicatorStyle;

  /// Every [AntStatistic]'s look.
  final AntStyle? statisticStyle;

  /// Every [AntTable]'s and [AntDataTable]'s look.
  final AntStyle? tableStyle;

  /// Every [AntTree]'s look.
  final AntStyle? treeStyle;

  /// Every [AntDrawer]'s look.
  final AntStyle? drawerStyle;

  /// Every [AntSplitter]'s look.
  final AntStyle? splitterStyle;

  /// Every [AntFloatButton]'s look.
  final AntStyle? floatButtonStyle;

  /// Every [AntLayout]'s look.
  final AntStyle? layoutStyle;

  /// Every [AntSider]'s look.
  final AntStyle? siderStyle;

  /// Every [AntReorderableList]'s look.
  final AntStyle? reorderableListStyle;

  /// Every [AntBoard]'s look.
  final AntStyle? boardStyle;

  /// Every [AntCarousel]'s look.
  final AntStyle? carouselStyle;

  /// Every [AntRefreshIndicator]'s look.
  final AntStyle? refreshIndicatorStyle;

  /// Every [AntAnimatedRows]'s look.
  final AntStyle? animatedRowsStyle;

  /// Every [AntSwap]'s look.
  final AntStyle? swapStyle;

  /// Every [AntCounter]'s look.
  final AntStyle? counterStyle;

  /// Every [AntToolbar]'s look.
  final AntStyle? toolbarStyle;

  /// Every [AntScrollArea]'s look.
  final AntStyle? scrollAreaStyle;

  /// Every [AntImage]'s look.
  final AntStyle? imageStyle;

  /// Every [AntUploadZone]'s, [AntUploadList]'s and [AntUploadPictures]' look.
  final AntStyle? uploadStyle;

  /// Every [AntColorPicker]'s look.
  final AntStyle? colorPickerStyle;

  /// Every [AntLineChart]'s and every other chart's look.
  final AntStyle? chartStyle;

  /// Every [AntSparkline]'s look.
  final AntStyle? sparklineStyle;

  /// Every [AntChatBubble]'s look.
  final AntStyle? chatBubbleStyle;

  /// Every [AntSender]'s look.
  final AntStyle? senderStyle;

  /// Every [AntArrivingText]'s look.
  final AntStyle? arrivingTextStyle;

  /// Every [AntFollowEnd]'s look.
  final AntStyle? followEndStyle;

  /// Every [AntWorkMark]'s look.
  final AntStyle? workMarkStyle;

  /// Every [AntCodeBlock]'s look.
  final AntStyle? codeBlockStyle;

  /// Every [AntSoundBars]'s look.
  final AntStyle? soundBarsStyle;

  /// Every [AntActionBar]'s look.
  final AntStyle? actionBarStyle;

  /// Every [AntSlideToConfirm]'s and [AntHoldToConfirm]'s look.
  final AntStyle? confirmStyle;

  /// Every [AntDialPicker]'s and [AntRulerPicker]'s look.
  final AntStyle? valuePickerStyle;

  /// Every [AntMeter]'s look.
  final AntStyle? meterStyle;

  /// Whether the phone's parts show. [AntTheme.of] always knows.
  bool get isMobile => formFactor == AntFormFactor.mobile;

  /// What the parts that show are drawn from.
  AntTokens get tokens => isMobile ? mobile : desktop;

  /// The colours.
  AntColors get colors => tokens.colors;

  /// The type.
  AntTextTheme get textTheme => tokens.textTheme;

  /// The heights and the room.
  AntMetrics get metrics => tokens.metrics;

  /// The corners.
  AntCorners get corners => tokens.corners;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// This with the parts of [formFactor].
  AntThemeData at(AntFormFactor formFactor) =>
      formFactor == this.formFactor ? this : copyWith(formFactor: formFactor);

  /// A copy with the values given changed.
  AntThemeData copyWith({
    AntTokens? desktop,
    AntTokens? mobile,
    AntFormFactor? formFactor,
    RawGlyphs? glyphs,
    AntStyle? buttonStyle,
    AntStyle? inputStyle,
    AntStyle? selectStyle,
    AntStyle? checkboxStyle,
    AntStyle? radioStyle,
    AntStyle? switchStyle,
    AntStyle? segmentedStyle,
    AntStyle? tabsStyle,
    AntStyle? menuStyle,
    AntStyle? dropdownStyle,
    AntStyle? modalStyle,
    AntStyle? cardStyle,
    AntStyle? listStyle,
    AntStyle? listItemStyle,
    AntStyle? tagStyle,
    AntStyle? badgeStyle,
    AntStyle? messageStyle,
    AntStyle? spinStyle,
    AntStyle? tabBarStyle,
    AntStyle? navBarStyle,
    AntStyle? popupStyle,
    AntStyle? actionSheetStyle,
    AntStyle? pickerStyle,
    AntStyle? swipeActionStyle,
    AntStyle? linkStyle,
    AntStyle? dividerStyle,
    AntStyle? avatarStyle,
    AntStyle? tooltipStyle,
    AntStyle? popoverStyle,
    AntStyle? alertStyle,
    AntStyle? progressStyle,
    AntStyle? skeletonStyle,
    AntStyle? emptyStyle,
    AntStyle? resultStyle,
    AntStyle? breadcrumbStyle,
    AntStyle? collapseStyle,
    AntStyle? descriptionsStyle,
    AntStyle? calendarStyle,
    AntStyle? sliderStyle,
    AntStyle? rateStyle,
    AntStyle? stepsStyle,
    AntStyle? timelineStyle,
    AntStyle? paginationStyle,
    AntStyle? pageIndicatorStyle,
    AntStyle? statisticStyle,
    AntStyle? tableStyle,
    AntStyle? treeStyle,
    AntStyle? drawerStyle,
    AntStyle? splitterStyle,
    AntStyle? floatButtonStyle,
    AntStyle? layoutStyle,
    AntStyle? siderStyle,
    AntStyle? reorderableListStyle,
    AntStyle? boardStyle,
    AntStyle? carouselStyle,
    AntStyle? refreshIndicatorStyle,
    AntStyle? animatedRowsStyle,
    AntStyle? swapStyle,
    AntStyle? counterStyle,
    AntStyle? toolbarStyle,
    AntStyle? scrollAreaStyle,
    AntStyle? imageStyle,
    AntStyle? uploadStyle,
    AntStyle? colorPickerStyle,
    AntStyle? chartStyle,
    AntStyle? sparklineStyle,
    AntStyle? chatBubbleStyle,
    AntStyle? senderStyle,
    AntStyle? arrivingTextStyle,
    AntStyle? followEndStyle,
    AntStyle? workMarkStyle,
    AntStyle? codeBlockStyle,
    AntStyle? soundBarsStyle,
    AntStyle? actionBarStyle,
    AntStyle? confirmStyle,
    AntStyle? valuePickerStyle,
    AntStyle? meterStyle,
  }) => AntThemeData(
    desktop: desktop ?? this.desktop,
    mobile: mobile ?? this.mobile,
    formFactor: formFactor ?? this.formFactor,
    glyphs: glyphs ?? this.glyphs,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    inputStyle: inputStyle ?? this.inputStyle,
    selectStyle: selectStyle ?? this.selectStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    tabsStyle: tabsStyle ?? this.tabsStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    dropdownStyle: dropdownStyle ?? this.dropdownStyle,
    modalStyle: modalStyle ?? this.modalStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listStyle: listStyle ?? this.listStyle,
    listItemStyle: listItemStyle ?? this.listItemStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    messageStyle: messageStyle ?? this.messageStyle,
    spinStyle: spinStyle ?? this.spinStyle,
    tabBarStyle: tabBarStyle ?? this.tabBarStyle,
    navBarStyle: navBarStyle ?? this.navBarStyle,
    popupStyle: popupStyle ?? this.popupStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    pickerStyle: pickerStyle ?? this.pickerStyle,
    swipeActionStyle: swipeActionStyle ?? this.swipeActionStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    alertStyle: alertStyle ?? this.alertStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    emptyStyle: emptyStyle ?? this.emptyStyle,
    resultStyle: resultStyle ?? this.resultStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    collapseStyle: collapseStyle ?? this.collapseStyle,
    descriptionsStyle: descriptionsStyle ?? this.descriptionsStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    rateStyle: rateStyle ?? this.rateStyle,
    stepsStyle: stepsStyle ?? this.stepsStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    pageIndicatorStyle: pageIndicatorStyle ?? this.pageIndicatorStyle,
    statisticStyle: statisticStyle ?? this.statisticStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    drawerStyle: drawerStyle ?? this.drawerStyle,
    splitterStyle: splitterStyle ?? this.splitterStyle,
    floatButtonStyle: floatButtonStyle ?? this.floatButtonStyle,
    layoutStyle: layoutStyle ?? this.layoutStyle,
    siderStyle: siderStyle ?? this.siderStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    imageStyle: imageStyle ?? this.imageStyle,
    uploadStyle: uploadStyle ?? this.uploadStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    sparklineStyle: sparklineStyle ?? this.sparklineStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    senderStyle: senderStyle ?? this.senderStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    actionBarStyle: actionBarStyle ?? this.actionBarStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    valuePickerStyle: valuePickerStyle ?? this.valuePickerStyle,
    meterStyle: meterStyle ?? this.meterStyle,
  );

  /// Between [a] and [b], for a change of theme that takes a while.
  static AntThemeData lerp(AntThemeData a, AntThemeData b, double t) =>
      identical(a, b)
      ? a
      : (t < 0.5 ? a : b).copyWith(
          desktop: AntTokens.lerp(a.desktop, b.desktop, t),
          mobile: AntTokens.lerp(a.mobile, b.mobile, t),
        );

  List<Object?> get _all => [
    desktop,
    mobile,
    formFactor,
    glyphs,
    buttonStyle,
    inputStyle,
    selectStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    segmentedStyle,
    tabsStyle,
    menuStyle,
    dropdownStyle,
    modalStyle,
    cardStyle,
    listStyle,
    listItemStyle,
    tagStyle,
    badgeStyle,
    messageStyle,
    spinStyle,
    tabBarStyle,
    navBarStyle,
    popupStyle,
    actionSheetStyle,
    pickerStyle,
    swipeActionStyle,
    linkStyle,
    dividerStyle,
    avatarStyle,
    tooltipStyle,
    popoverStyle,
    alertStyle,
    progressStyle,
    skeletonStyle,
    emptyStyle,
    resultStyle,
    breadcrumbStyle,
    collapseStyle,
    descriptionsStyle,
    calendarStyle,
    sliderStyle,
    rateStyle,
    stepsStyle,
    timelineStyle,
    paginationStyle,
    pageIndicatorStyle,
    statisticStyle,
    tableStyle,
    treeStyle,
    drawerStyle,
    splitterStyle,
    floatButtonStyle,
    layoutStyle,
    siderStyle,
    reorderableListStyle,
    boardStyle,
    carouselStyle,
    refreshIndicatorStyle,
    animatedRowsStyle,
    swapStyle,
    counterStyle,
    toolbarStyle,
    scrollAreaStyle,
    imageStyle,
    uploadStyle,
    colorPickerStyle,
    chartStyle,
    sparklineStyle,
    chatBubbleStyle,
    senderStyle,
    arrivingTextStyle,
    followEndStyle,
    workMarkStyle,
    codeBlockStyle,
    soundBarsStyle,
    actionBarStyle,
    confirmStyle,
    valuePickerStyle,
    meterStyle,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AntThemeData && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<AntTokens>('desktop', desktop))
      ..add(DiagnosticsProperty<AntTokens>('mobile', mobile))
      ..add(
        EnumProperty<AntFormFactor>(
          'formFactor',
          formFactor,
          defaultValue: null,
        ),
      );
  }
}

/// Gives a subtree Ant Design's theme.
///
/// {@category Theme}
class AntTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const AntTheme({super.key, required this.data, required this.child});

  /// The theme.
  final AntThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of Ant Design's parts: 40 by 40 for a finger and 24 by
  /// 24 for a pointer. A part drawn smaller takes a tap over that much round
  /// it. [AntTheme] declares them unless a `RawTapTargetScope` over it declares
  /// the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: AntApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final AntThemeData _fallback = AntThemeData.light(
    formFactor: AntFormFactor.desktop,
  );

  /// The theme above [context] with the parts that show there, or the light
  /// one of a computer when there is none.
  static AntThemeData of(BuildContext context) => maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static AntThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AntScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final data = antResolve(
      this.data,
      formFactor: this.data.formFactor ?? AntFormFactor.of(context),
      platform: RawPlatformScope.of(context),
      strong: MediaQuery.maybeHighContrastOf(context) ?? false,
    );
    final themed = _AntScope(
      given: this.data,
      data: data,
      child: AntDefaults(data: data, child: child),
    );
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<AntThemeData>('data', data));
  }
}

/// The words, icons and marks of [data] for what names no style of its own. Not
/// exported.
class AntDefaults extends StatelessWidget {
  /// Sets them for [child].
  const AntDefaults({super.key, required this.data, required this.child});

  /// The theme.
  final AntThemeData data;

  /// What takes them.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    final type = data.textTheme;
    return IconTheme(
      data: IconThemeData(
        color: colors.text,
        // As large as the words, as an icon among them is.
        size: type.base.fontSize,
        applyTextScaling: true,
      ),
      child: DefaultSelectionStyle(
        cursorColor: data.isMobile ? colors.primary.base : colors.text,
        selectionColor: colors.primary.base.withValues(alpha: 0.25),
        child: DefaultTextStyle(
          // A phone's running text is small.
          style: data.isMobile ? type.small : type.base,
          child: RawTypefaceScope.merge(
            typefaces: [type.typeface, type.codeTypeface],
            child: child,
          ),
        ),
      ),
    );
  }
}

class _AntScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _AntScope({
    required this.given,
    required this.data,
    required super.child,
  });

  // As the app gave it.
  final AntThemeData given;

  // As this window shows it.
  final AntThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      AntTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_AntScope old) =>
      !identical(data, old.data) && data != old.data;
}
