import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../parts/action_bar.dart';
import '../parts/action_button.dart';
import '../parts/action_group.dart';
import '../parts/animated_rows.dart';
import '../parts/app_bar.dart';
import '../parts/arriving_text.dart';
import '../parts/avatar.dart';
import '../parts/badge.dart';
import '../parts/board.dart';
import '../parts/button.dart';
import '../parts/calendar.dart';
import '../parts/card.dart';
import '../parts/carousel.dart';
import '../parts/charts.dart';
import '../parts/chat_bubble.dart';
import '../parts/choices.dart';
import '../parts/code_block.dart';
import '../parts/color_picker.dart';
import '../parts/command_palette.dart';
import '../parts/confirm.dart';
import '../parts/counter.dart';
import '../parts/dialog.dart';
import '../parts/disclosure.dart';
import '../parts/drop_zone.dart';
import '../parts/floating_action_button.dart';
import '../parts/follow_end.dart';
import '../parts/illustrated_message.dart';
import '../parts/image_viewer.dart';
import '../parts/inline_alert.dart';
import '../parts/link.dart';
import '../parts/list.dart';
import '../parts/media.dart';
import '../parts/menu.dart';
import '../parts/meter.dart';
import '../parts/navigation.dart';
import '../parts/pagination.dart';
import '../parts/picker.dart';
import '../parts/pixel_loader.dart';
import '../parts/popover.dart';
import '../parts/progress.dart';
import '../parts/prompt_field.dart';
import '../parts/rating.dart';
import '../parts/refresh_indicator.dart';
import '../parts/reorderable_list.dart';
import '../parts/scroll_area.dart';
import '../parts/section_header.dart';
import '../parts/segmented_control.dart';
import '../parts/select_boxes.dart';
import '../parts/sheet.dart';
import '../parts/skeleton.dart';
import '../parts/slider.dart';
import '../parts/sound_bars.dart';
import '../parts/sparkline.dart';
import '../parts/split_view.dart';
import '../parts/stat.dart';
import '../parts/status_light.dart';
import '../parts/step_progress.dart';
import '../parts/swap.dart';
import '../parts/swipe_actions.dart';
import '../parts/table.dart';
import '../parts/tabs.dart';
import '../parts/tag.dart';
import '../parts/text_field.dart';
import '../parts/timeline.dart';
import '../parts/toast.dart';
import '../parts/toolbar.dart';
import '../parts/tooltip.dart';
import '../parts/tree.dart';
import '../parts/value_pickers.dart';
import '../parts/work_mark.dart';
import 'colors.dart';
import 'palette.dart';
import 'scale.dart';
import 'shape.dart';
import 'strong.dart';
import 'style.dart';
import 'text_theme.dart';

/// Spectrum's theme: its colours, its type, its corners, how large it is drawn,
/// and one look for each kind of part.
///
/// ```dart
/// SpectrumApp(
///   theme: SpectrumThemeData.light(
///     accent: SpectrumHue.indigo,
///     // Buttons as square as the tools, and nothing else.
///     corners: const SpectrumCorners(button: 8),
///   ),
///   home: const Files(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class SpectrumThemeData with Diagnosticable {
  /// Every value given.
  SpectrumThemeData({
    required this.colors,
    required this.textTheme,
    this.corners = const SpectrumCorners(),
    this.outlinedButtons = const {},
    this.scale,
    RawGlyphs? glyphs,
    this.buttonStyle,
    this.actionButtonStyle,
    this.toggleButtonStyle,
    this.progressStyle,
    this.textFieldStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.pickerStyle,
    this.menuStyle,
    this.popoverStyle,
    this.tabStyle,
    this.segmentedStyle,
    this.dialogStyle,
    this.cardStyle,
    this.listStyle,
    this.listTileStyle,
    this.toastStyle,
    this.linkStyle,
    this.badgeStyle,
    this.statusLightStyle,
    this.avatarStyle,
    this.meterStyle,
    this.tagStyle,
    this.tooltipStyle,
    this.inlineAlertStyle,
    this.disclosureStyle,
    this.illustratedMessageStyle,
    this.dropZoneStyle,
    this.skeletonStyle,
    this.counterStyle,
    this.mediaStyle,
    this.selectBoxStyle,
    this.calendarStyle,
    this.sliderStyle,
    this.colorPickerStyle,
    this.tableStyle,
    this.treeStyle,
    this.timelineStyle,
    this.statStyle,
    this.stepProgressStyle,
    this.paginationStyle,
    this.pageDotsStyle,
    this.ratingStyle,
    this.toolbarStyle,
    this.splitViewStyle,
    this.sectionHeaderStyle,
    this.sparklineStyle,
    this.navigationStyle,
    this.appBarStyle,
    this.sheetStyle,
    this.floatingActionButtonStyle,
    this.commandPaletteStyle,
    this.followEndStyle,
    this.swipeActionsStyle,
    this.reorderableListStyle,
    this.refreshIndicatorStyle,
    this.carouselStyle,
    this.scrollAreaStyle,
    this.swapStyle,
    this.animatedRowsStyle,
    this.chartStyle,
    this.pixelLoaderStyle,
    this.promptFieldStyle,
    this.chatBubbleStyle,
    this.workMarkStyle,
    this.arrivingTextStyle,
    this.codeBlockStyle,
    this.soundBarsStyle,
    this.valuePickerStyle,
    this.actionBarStyle,
    this.confirmStyle,
    this.boardStyle,
    this.imageViewerStyle,
  }) : glyphs = glyphs ?? spectrumGlyphs;

  /// The light look. [accent] is one of Spectrum's hues, or
  /// [accentColor] an app's own colour; [typeface] the app's own in place of
  /// the bundled one. [scale] is a pointer's or a finger's size for every
  /// device; the device's own when null.
  factory SpectrumThemeData.light({
    SpectrumHue? accent,
    Color? accentColor,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    SpectrumCorners corners = const SpectrumCorners(),
    Set<SpectrumButtonVariant> outlinedButtons = const {},
    SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
    SpectrumStyle? pickerStyle,
    SpectrumStyle? menuStyle,
    SpectrumStyle? popoverStyle,
    SpectrumStyle? tabStyle,
    SpectrumStyle? segmentedStyle,
    SpectrumStyle? dialogStyle,
    SpectrumStyle? cardStyle,
    SpectrumStyle? listStyle,
    SpectrumStyle? listTileStyle,
    SpectrumStyle? toastStyle,
    SpectrumStyle? linkStyle,
    SpectrumStyle? badgeStyle,
    SpectrumStyle? statusLightStyle,
    SpectrumStyle? avatarStyle,
    SpectrumStyle? meterStyle,
    SpectrumStyle? tagStyle,
    SpectrumStyle? tooltipStyle,
    SpectrumStyle? inlineAlertStyle,
    SpectrumStyle? disclosureStyle,
    SpectrumStyle? illustratedMessageStyle,
    SpectrumStyle? dropZoneStyle,
    SpectrumStyle? skeletonStyle,
    SpectrumStyle? counterStyle,
    SpectrumStyle? mediaStyle,
    SpectrumStyle? selectBoxStyle,
    SpectrumStyle? calendarStyle,
    SpectrumStyle? sliderStyle,
    SpectrumStyle? colorPickerStyle,
    SpectrumStyle? tableStyle,
    SpectrumStyle? treeStyle,
    SpectrumStyle? timelineStyle,
    SpectrumStyle? statStyle,
    SpectrumStyle? stepProgressStyle,
    SpectrumStyle? paginationStyle,
    SpectrumStyle? pageDotsStyle,
    SpectrumStyle? ratingStyle,
    SpectrumStyle? toolbarStyle,
    SpectrumStyle? splitViewStyle,
    SpectrumStyle? sectionHeaderStyle,
    SpectrumStyle? sparklineStyle,
    SpectrumStyle? navigationStyle,
    SpectrumStyle? appBarStyle,
    SpectrumStyle? sheetStyle,
    SpectrumStyle? floatingActionButtonStyle,
    SpectrumStyle? commandPaletteStyle,
    SpectrumStyle? followEndStyle,
    SpectrumStyle? swipeActionsStyle,
    SpectrumStyle? reorderableListStyle,
    SpectrumStyle? refreshIndicatorStyle,
    SpectrumStyle? carouselStyle,
    SpectrumStyle? scrollAreaStyle,
    SpectrumStyle? swapStyle,
    SpectrumStyle? animatedRowsStyle,
    SpectrumStyle? chartStyle,
    SpectrumStyle? pixelLoaderStyle,
    SpectrumStyle? promptFieldStyle,
    SpectrumStyle? chatBubbleStyle,
    SpectrumStyle? workMarkStyle,
    SpectrumStyle? arrivingTextStyle,
    SpectrumStyle? codeBlockStyle,
    SpectrumStyle? soundBarsStyle,
    SpectrumStyle? valuePickerStyle,
    SpectrumStyle? actionBarStyle,
    SpectrumStyle? confirmStyle,
    SpectrumStyle? boardStyle,
    SpectrumStyle? imageViewerStyle,
  }) {
    assert(
      accent == null || accentColor == null,
      'Give a hue or a colour, not both.',
    );
    final own = SpectrumColors.light;
    final colors = accentColor != null
        ? own.withAccent(SpectrumRamp.from(accentColor))
        : accent != null
        ? own.withAccent(own.palette[accent])
        : own;
    return SpectrumThemeData(
      colors: colors,
      textTheme: SpectrumTextTheme.from(
        colors,
        typeface: typeface ?? SpectrumTextTheme.frameSans,
        codeTypeface: codeTypeface ?? SpectrumTextTheme.frameCode,
        scale: scale ?? SpectrumScale.medium,
      ),
      corners: corners,
      outlinedButtons: outlinedButtons,
      scale: scale,
      glyphs: glyphs,
      buttonStyle: buttonStyle,
      actionButtonStyle: actionButtonStyle,
      toggleButtonStyle: toggleButtonStyle,
      progressStyle: progressStyle,
      textFieldStyle: textFieldStyle,
      checkboxStyle: checkboxStyle,
      radioStyle: radioStyle,
      switchStyle: switchStyle,
      pickerStyle: pickerStyle,
      menuStyle: menuStyle,
      popoverStyle: popoverStyle,
      tabStyle: tabStyle,
      segmentedStyle: segmentedStyle,
      dialogStyle: dialogStyle,
      cardStyle: cardStyle,
      listStyle: listStyle,
      listTileStyle: listTileStyle,
      toastStyle: toastStyle,
      linkStyle: linkStyle,
      badgeStyle: badgeStyle,
      statusLightStyle: statusLightStyle,
      avatarStyle: avatarStyle,
      meterStyle: meterStyle,
      tagStyle: tagStyle,
      tooltipStyle: tooltipStyle,
      inlineAlertStyle: inlineAlertStyle,
      disclosureStyle: disclosureStyle,
      illustratedMessageStyle: illustratedMessageStyle,
      dropZoneStyle: dropZoneStyle,
      skeletonStyle: skeletonStyle,
      counterStyle: counterStyle,
      mediaStyle: mediaStyle,
      selectBoxStyle: selectBoxStyle,
      calendarStyle: calendarStyle,
      sliderStyle: sliderStyle,
      colorPickerStyle: colorPickerStyle,
      tableStyle: tableStyle,
      treeStyle: treeStyle,
      timelineStyle: timelineStyle,
      statStyle: statStyle,
      stepProgressStyle: stepProgressStyle,
      paginationStyle: paginationStyle,
      pageDotsStyle: pageDotsStyle,
      ratingStyle: ratingStyle,
      toolbarStyle: toolbarStyle,
      splitViewStyle: splitViewStyle,
      sectionHeaderStyle: sectionHeaderStyle,
      sparklineStyle: sparklineStyle,
      navigationStyle: navigationStyle,
      appBarStyle: appBarStyle,
      sheetStyle: sheetStyle,
      floatingActionButtonStyle: floatingActionButtonStyle,
      commandPaletteStyle: commandPaletteStyle,
      followEndStyle: followEndStyle,
      swipeActionsStyle: swipeActionsStyle,
      reorderableListStyle: reorderableListStyle,
      refreshIndicatorStyle: refreshIndicatorStyle,
      carouselStyle: carouselStyle,
      scrollAreaStyle: scrollAreaStyle,
      swapStyle: swapStyle,
      animatedRowsStyle: animatedRowsStyle,
      chartStyle: chartStyle,
      pixelLoaderStyle: pixelLoaderStyle,
      promptFieldStyle: promptFieldStyle,
      chatBubbleStyle: chatBubbleStyle,
      workMarkStyle: workMarkStyle,
      arrivingTextStyle: arrivingTextStyle,
      codeBlockStyle: codeBlockStyle,
      soundBarsStyle: soundBarsStyle,
      valuePickerStyle: valuePickerStyle,
      actionBarStyle: actionBarStyle,
      confirmStyle: confirmStyle,
      boardStyle: boardStyle,
      imageViewerStyle: imageViewerStyle,
    );
  }

  /// The dark look, with the same values to give as [SpectrumThemeData.light].
  factory SpectrumThemeData.dark({
    SpectrumHue? accent,
    Color? accentColor,
    RawTypeface? typeface,
    RawTypeface? codeTypeface,
    SpectrumCorners corners = const SpectrumCorners(),
    Set<SpectrumButtonVariant> outlinedButtons = const {},
    SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
    SpectrumStyle? pickerStyle,
    SpectrumStyle? menuStyle,
    SpectrumStyle? popoverStyle,
    SpectrumStyle? tabStyle,
    SpectrumStyle? segmentedStyle,
    SpectrumStyle? dialogStyle,
    SpectrumStyle? cardStyle,
    SpectrumStyle? listStyle,
    SpectrumStyle? listTileStyle,
    SpectrumStyle? toastStyle,
    SpectrumStyle? linkStyle,
    SpectrumStyle? badgeStyle,
    SpectrumStyle? statusLightStyle,
    SpectrumStyle? avatarStyle,
    SpectrumStyle? meterStyle,
    SpectrumStyle? tagStyle,
    SpectrumStyle? tooltipStyle,
    SpectrumStyle? inlineAlertStyle,
    SpectrumStyle? disclosureStyle,
    SpectrumStyle? illustratedMessageStyle,
    SpectrumStyle? dropZoneStyle,
    SpectrumStyle? skeletonStyle,
    SpectrumStyle? counterStyle,
    SpectrumStyle? mediaStyle,
    SpectrumStyle? selectBoxStyle,
    SpectrumStyle? calendarStyle,
    SpectrumStyle? sliderStyle,
    SpectrumStyle? colorPickerStyle,
    SpectrumStyle? tableStyle,
    SpectrumStyle? treeStyle,
    SpectrumStyle? timelineStyle,
    SpectrumStyle? statStyle,
    SpectrumStyle? stepProgressStyle,
    SpectrumStyle? paginationStyle,
    SpectrumStyle? pageDotsStyle,
    SpectrumStyle? ratingStyle,
    SpectrumStyle? toolbarStyle,
    SpectrumStyle? splitViewStyle,
    SpectrumStyle? sectionHeaderStyle,
    SpectrumStyle? sparklineStyle,
    SpectrumStyle? navigationStyle,
    SpectrumStyle? appBarStyle,
    SpectrumStyle? sheetStyle,
    SpectrumStyle? floatingActionButtonStyle,
    SpectrumStyle? commandPaletteStyle,
    SpectrumStyle? followEndStyle,
    SpectrumStyle? swipeActionsStyle,
    SpectrumStyle? reorderableListStyle,
    SpectrumStyle? refreshIndicatorStyle,
    SpectrumStyle? carouselStyle,
    SpectrumStyle? scrollAreaStyle,
    SpectrumStyle? swapStyle,
    SpectrumStyle? animatedRowsStyle,
    SpectrumStyle? chartStyle,
    SpectrumStyle? pixelLoaderStyle,
    SpectrumStyle? promptFieldStyle,
    SpectrumStyle? chatBubbleStyle,
    SpectrumStyle? workMarkStyle,
    SpectrumStyle? arrivingTextStyle,
    SpectrumStyle? codeBlockStyle,
    SpectrumStyle? soundBarsStyle,
    SpectrumStyle? valuePickerStyle,
    SpectrumStyle? actionBarStyle,
    SpectrumStyle? confirmStyle,
    SpectrumStyle? boardStyle,
    SpectrumStyle? imageViewerStyle,
  }) {
    assert(
      accent == null || accentColor == null,
      'Give a hue or a colour, not both.',
    );
    final own = SpectrumColors.dark;
    final colors = accentColor != null
        ? own.withAccent(SpectrumRamp.from(accentColor, dark: true))
        : accent != null
        ? own.withAccent(own.palette[accent])
        : own;
    return SpectrumThemeData(
      colors: colors,
      textTheme: SpectrumTextTheme.from(
        colors,
        typeface: typeface ?? SpectrumTextTheme.frameSans,
        codeTypeface: codeTypeface ?? SpectrumTextTheme.frameCode,
        scale: scale ?? SpectrumScale.medium,
      ),
      corners: corners,
      outlinedButtons: outlinedButtons,
      scale: scale,
      glyphs: glyphs,
      buttonStyle: buttonStyle,
      actionButtonStyle: actionButtonStyle,
      toggleButtonStyle: toggleButtonStyle,
      progressStyle: progressStyle,
      textFieldStyle: textFieldStyle,
      checkboxStyle: checkboxStyle,
      radioStyle: radioStyle,
      switchStyle: switchStyle,
      pickerStyle: pickerStyle,
      menuStyle: menuStyle,
      popoverStyle: popoverStyle,
      tabStyle: tabStyle,
      segmentedStyle: segmentedStyle,
      dialogStyle: dialogStyle,
      cardStyle: cardStyle,
      listStyle: listStyle,
      listTileStyle: listTileStyle,
      toastStyle: toastStyle,
      linkStyle: linkStyle,
      badgeStyle: badgeStyle,
      statusLightStyle: statusLightStyle,
      avatarStyle: avatarStyle,
      meterStyle: meterStyle,
      tagStyle: tagStyle,
      tooltipStyle: tooltipStyle,
      inlineAlertStyle: inlineAlertStyle,
      disclosureStyle: disclosureStyle,
      illustratedMessageStyle: illustratedMessageStyle,
      dropZoneStyle: dropZoneStyle,
      skeletonStyle: skeletonStyle,
      counterStyle: counterStyle,
      mediaStyle: mediaStyle,
      selectBoxStyle: selectBoxStyle,
      calendarStyle: calendarStyle,
      sliderStyle: sliderStyle,
      colorPickerStyle: colorPickerStyle,
      tableStyle: tableStyle,
      treeStyle: treeStyle,
      timelineStyle: timelineStyle,
      statStyle: statStyle,
      stepProgressStyle: stepProgressStyle,
      paginationStyle: paginationStyle,
      pageDotsStyle: pageDotsStyle,
      ratingStyle: ratingStyle,
      toolbarStyle: toolbarStyle,
      splitViewStyle: splitViewStyle,
      sectionHeaderStyle: sectionHeaderStyle,
      sparklineStyle: sparklineStyle,
      navigationStyle: navigationStyle,
      appBarStyle: appBarStyle,
      sheetStyle: sheetStyle,
      floatingActionButtonStyle: floatingActionButtonStyle,
      commandPaletteStyle: commandPaletteStyle,
      followEndStyle: followEndStyle,
      swipeActionsStyle: swipeActionsStyle,
      reorderableListStyle: reorderableListStyle,
      refreshIndicatorStyle: refreshIndicatorStyle,
      carouselStyle: carouselStyle,
      scrollAreaStyle: scrollAreaStyle,
      swapStyle: swapStyle,
      animatedRowsStyle: animatedRowsStyle,
      chartStyle: chartStyle,
      pixelLoaderStyle: pixelLoaderStyle,
      promptFieldStyle: promptFieldStyle,
      chatBubbleStyle: chatBubbleStyle,
      workMarkStyle: workMarkStyle,
      arrivingTextStyle: arrivingTextStyle,
      codeBlockStyle: codeBlockStyle,
      soundBarsStyle: soundBarsStyle,
      valuePickerStyle: valuePickerStyle,
      actionBarStyle: actionBarStyle,
      confirmStyle: confirmStyle,
      boardStyle: boardStyle,
      imageViewerStyle: imageViewerStyle,
    );
  }

  /// The colours.
  final SpectrumColors colors;

  /// The type.
  final SpectrumTextTheme textTheme;

  /// The corners of the parts.
  final SpectrumCorners corners;

  /// The variants of a [SpectrumButton] and a [SpectrumSplitButton] that have an
  /// edge alone where a button gives no [SpectrumButton.fillStyle]; the others
  /// are filled. The first Spectrum's:
  ///
  /// ```dart
  /// SpectrumThemeData.light(
  ///   outlinedButtons: const {
  ///     SpectrumButtonVariant.primary,
  ///     SpectrumButtonVariant.secondary,
  ///     SpectrumButtonVariant.negative,
  ///   },
  /// )
  /// ```
  final Set<SpectrumButtonVariant> outlinedButtons;

  /// How large everything is drawn; [SpectrumScale.of] the device when null.
  final SpectrumScale? scale;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Every [SpectrumButton]'s look.
  final SpectrumStyle? buttonStyle;

  /// Every [SpectrumActionButton]'s and [SpectrumCloseButton]'s look.
  final SpectrumStyle? actionButtonStyle;

  /// Every [SpectrumToggleButton]'s and [SpectrumToggleButtonGroup]'s look.
  final SpectrumStyle? toggleButtonStyle;

  /// Every [SpectrumProgressBar]'s and [SpectrumProgressCircle]'s look.
  final SpectrumStyle? progressStyle;

  /// Every [SpectrumTextField]'s and [SpectrumSearchField]'s look.
  final SpectrumStyle? textFieldStyle;

  /// Every [SpectrumCheckbox]'s look.
  final SpectrumStyle? checkboxStyle;

  /// Every [SpectrumRadio]'s look.
  final SpectrumStyle? radioStyle;

  /// Every [SpectrumSwitch]'s look.
  final SpectrumStyle? switchStyle;

  /// Every [SpectrumPicker]'s look.
  final SpectrumStyle? pickerStyle;

  /// Every menu's: a [SpectrumMenu]'s, a [SpectrumPicker]'s look.
  final SpectrumStyle? menuStyle;

  /// Every [SpectrumPopover]'s and [SpectrumHoverCard]'s look.
  final SpectrumStyle? popoverStyle;

  /// Every [SpectrumTabs]'s look.
  final SpectrumStyle? tabStyle;

  /// Every [SpectrumSegmentedControl]'s look.
  final SpectrumStyle? segmentedStyle;

  /// Every [SpectrumDialog]'s look.
  final SpectrumStyle? dialogStyle;

  /// Every [SpectrumCard]'s look.
  final SpectrumStyle? cardStyle;

  /// Every [SpectrumList]'s look.
  final SpectrumStyle? listStyle;

  /// Every [SpectrumListTile]'s look.
  final SpectrumStyle? listTileStyle;

  /// Every toast's in a [SpectrumToaster] look.
  final SpectrumStyle? toastStyle;

  /// Every [SpectrumLink]'s look.
  final SpectrumStyle? linkStyle;

  /// Every [SpectrumBadge]'s and [SpectrumNotificationBadge]'s look.
  final SpectrumStyle? badgeStyle;

  /// Every [SpectrumStatusLight]'s look.
  final SpectrumStyle? statusLightStyle;

  /// Every [SpectrumAvatar]'s look.
  final SpectrumStyle? avatarStyle;

  /// Every [SpectrumMeter]'s look.
  final SpectrumStyle? meterStyle;

  /// Every [SpectrumTag]'s look.
  final SpectrumStyle? tagStyle;

  /// Every [SpectrumTooltip]'s look.
  final SpectrumStyle? tooltipStyle;

  /// Every [SpectrumInlineAlert]'s look.
  final SpectrumStyle? inlineAlertStyle;

  /// Every [SpectrumDisclosure]'s title's look.
  final SpectrumStyle? disclosureStyle;

  /// Every [SpectrumIllustratedMessage]'s look.
  final SpectrumStyle? illustratedMessageStyle;

  /// Every [SpectrumDropZone]'s look.
  final SpectrumStyle? dropZoneStyle;

  /// Every [SpectrumSkeleton]'s look.
  final SpectrumStyle? skeletonStyle;

  /// How every [SpectrumCounter] moves look.
  final SpectrumStyle? counterStyle;

  /// Every [SpectrumMedia]'s look.
  final SpectrumStyle? mediaStyle;

  /// Every box's of a [SpectrumSelectBoxes] look.
  final SpectrumStyle? selectBoxStyle;

  /// Every [SpectrumCalendar]'s, and the calendar's a date field opens look.
  final SpectrumStyle? calendarStyle;

  /// Every [SpectrumSlider]'s and [SpectrumRangeSlider]'s look.
  final SpectrumStyle? sliderStyle;

  /// Every [SpectrumColorPicker]'s look.
  final SpectrumStyle? colorPickerStyle;

  /// Every [SpectrumTable]'s and [SpectrumDataTable]'s look.
  final SpectrumStyle? tableStyle;

  /// Every [SpectrumTree]'s look.
  final SpectrumStyle? treeStyle;

  /// Every [SpectrumTimeline]'s look.
  final SpectrumStyle? timelineStyle;

  /// Every [SpectrumStat]'s look.
  final SpectrumStyle? statStyle;

  /// Every [SpectrumStepProgress]'s look.
  final SpectrumStyle? stepProgressStyle;

  /// Every [SpectrumPagination]'s look.
  final SpectrumStyle? paginationStyle;

  /// Every [SpectrumPageDots]'s look.
  final SpectrumStyle? pageDotsStyle;

  /// Every [SpectrumRating]'s look.
  final SpectrumStyle? ratingStyle;

  /// Every [SpectrumToolbar]'s look.
  final SpectrumStyle? toolbarStyle;

  /// Every [SpectrumSplitView]'s handle's look.
  final SpectrumStyle? splitViewStyle;

  /// Every [SpectrumSectionHeader]'s look.
  final SpectrumStyle? sectionHeaderStyle;

  /// Every [SpectrumSparkline]'s look.
  final SpectrumStyle? sparklineStyle;

  /// The places' of every [SpectrumScaffold], [SpectrumNavigationBar] and [SpectrumSideNavigation] look.
  final SpectrumStyle? navigationStyle;

  /// Every [SpectrumAppBar]'s and [SpectrumSliverAppBar]'s look.
  final SpectrumStyle? appBarStyle;

  /// Every [SpectrumSheet]'s and [SpectrumSideSheet]'s look.
  final SpectrumStyle? sheetStyle;

  /// Every [SpectrumFloatingActionButton]'s look.
  final SpectrumStyle? floatingActionButtonStyle;

  /// Every [SpectrumCommandPalette]'s look.
  final SpectrumStyle? commandPaletteStyle;

  /// The button of every [SpectrumFollowEnd] look.
  final SpectrumStyle? followEndStyle;

  /// Every action's of a [SpectrumSwipeActions] look.
  final SpectrumStyle? swipeActionsStyle;

  /// Every [SpectrumReorderableList]'s rows look.
  final SpectrumStyle? reorderableListStyle;

  /// Every [SpectrumRefreshIndicator]'s look.
  final SpectrumStyle? refreshIndicatorStyle;

  /// Every [SpectrumCarousel]'s look.
  final SpectrumStyle? carouselStyle;

  /// Every [SpectrumScrollArea]'s bar and edge look.
  final SpectrumStyle? scrollAreaStyle;

  /// How every [SpectrumSwap] moves look.
  final SpectrumStyle? swapStyle;

  /// How the rows of every [SpectrumAnimatedRows] move look.
  final SpectrumStyle? animatedRowsStyle;

  /// Every chart's, from a [SpectrumLineChart]'s on look.
  final SpectrumStyle? chartStyle;

  /// Every [SpectrumPixelLoader]'s look.
  final SpectrumStyle? pixelLoaderStyle;

  /// Every [SpectrumPromptField]'s look.
  final SpectrumStyle? promptFieldStyle;

  /// Every [SpectrumChatBubble]'s look.
  final SpectrumStyle? chatBubbleStyle;

  /// Every [SpectrumWorkMark]'s look.
  final SpectrumStyle? workMarkStyle;

  /// How the words of every [SpectrumArrivingText] come look.
  final SpectrumStyle? arrivingTextStyle;

  /// Every [SpectrumCodeBlock]'s look.
  final SpectrumStyle? codeBlockStyle;

  /// Every [SpectrumSoundBars]'s look.
  final SpectrumStyle? soundBarsStyle;

  /// Every [SpectrumWheelPicker]'s, [SpectrumRulerPicker]'s and [SpectrumDialPicker]'s look.
  final SpectrumStyle? valuePickerStyle;

  /// Every [SpectrumActionBar]'s look.
  final SpectrumStyle? actionBarStyle;

  /// Every [SpectrumSlideToConfirm]'s and [SpectrumHoldToConfirm]'s look.
  final SpectrumStyle? confirmStyle;

  /// Every card's of a [SpectrumBoard] look.
  final SpectrumStyle? boardStyle;

  /// The buttons of every image viewer that a [SpectrumThumbnail] or showSpectrumImageViewer opens look.
  final SpectrumStyle? imageViewerStyle;

  /// Whether this is the dark look.
  bool get isDark => colors.isDark;

  /// A copy with the values given changed. New [colors] with no [textTheme]
  /// recolour the text and keep its sizes, weights and typeface.
  SpectrumThemeData copyWith({
    SpectrumColors? colors,
    SpectrumTextTheme? textTheme,
    SpectrumCorners? corners,
    Set<SpectrumButtonVariant>? outlinedButtons,
    SpectrumScale? scale,
    RawGlyphs? glyphs,
    SpectrumStyle? buttonStyle,
    SpectrumStyle? actionButtonStyle,
    SpectrumStyle? toggleButtonStyle,
    SpectrumStyle? progressStyle,
    SpectrumStyle? textFieldStyle,
    SpectrumStyle? checkboxStyle,
    SpectrumStyle? radioStyle,
    SpectrumStyle? switchStyle,
    SpectrumStyle? pickerStyle,
    SpectrumStyle? menuStyle,
    SpectrumStyle? popoverStyle,
    SpectrumStyle? tabStyle,
    SpectrumStyle? segmentedStyle,
    SpectrumStyle? dialogStyle,
    SpectrumStyle? cardStyle,
    SpectrumStyle? listStyle,
    SpectrumStyle? listTileStyle,
    SpectrumStyle? toastStyle,
    SpectrumStyle? linkStyle,
    SpectrumStyle? badgeStyle,
    SpectrumStyle? statusLightStyle,
    SpectrumStyle? avatarStyle,
    SpectrumStyle? meterStyle,
    SpectrumStyle? tagStyle,
    SpectrumStyle? tooltipStyle,
    SpectrumStyle? inlineAlertStyle,
    SpectrumStyle? disclosureStyle,
    SpectrumStyle? illustratedMessageStyle,
    SpectrumStyle? dropZoneStyle,
    SpectrumStyle? skeletonStyle,
    SpectrumStyle? counterStyle,
    SpectrumStyle? mediaStyle,
    SpectrumStyle? selectBoxStyle,
    SpectrumStyle? calendarStyle,
    SpectrumStyle? sliderStyle,
    SpectrumStyle? colorPickerStyle,
    SpectrumStyle? tableStyle,
    SpectrumStyle? treeStyle,
    SpectrumStyle? timelineStyle,
    SpectrumStyle? statStyle,
    SpectrumStyle? stepProgressStyle,
    SpectrumStyle? paginationStyle,
    SpectrumStyle? pageDotsStyle,
    SpectrumStyle? ratingStyle,
    SpectrumStyle? toolbarStyle,
    SpectrumStyle? splitViewStyle,
    SpectrumStyle? sectionHeaderStyle,
    SpectrumStyle? sparklineStyle,
    SpectrumStyle? navigationStyle,
    SpectrumStyle? appBarStyle,
    SpectrumStyle? sheetStyle,
    SpectrumStyle? floatingActionButtonStyle,
    SpectrumStyle? commandPaletteStyle,
    SpectrumStyle? followEndStyle,
    SpectrumStyle? swipeActionsStyle,
    SpectrumStyle? reorderableListStyle,
    SpectrumStyle? refreshIndicatorStyle,
    SpectrumStyle? carouselStyle,
    SpectrumStyle? scrollAreaStyle,
    SpectrumStyle? swapStyle,
    SpectrumStyle? animatedRowsStyle,
    SpectrumStyle? chartStyle,
    SpectrumStyle? pixelLoaderStyle,
    SpectrumStyle? promptFieldStyle,
    SpectrumStyle? chatBubbleStyle,
    SpectrumStyle? workMarkStyle,
    SpectrumStyle? arrivingTextStyle,
    SpectrumStyle? codeBlockStyle,
    SpectrumStyle? soundBarsStyle,
    SpectrumStyle? valuePickerStyle,
    SpectrumStyle? actionBarStyle,
    SpectrumStyle? confirmStyle,
    SpectrumStyle? boardStyle,
    SpectrumStyle? imageViewerStyle,
  }) => SpectrumThemeData(
    colors: colors ?? this.colors,
    textTheme:
        textTheme ??
        (colors == null
            ? this.textTheme
            : spectrumRecolored(this.textTheme, this.colors, colors)),
    corners: corners ?? this.corners,
    outlinedButtons: outlinedButtons ?? this.outlinedButtons,
    scale: scale ?? this.scale,
    glyphs: glyphs ?? this.glyphs,
    buttonStyle: buttonStyle ?? this.buttonStyle,
    actionButtonStyle: actionButtonStyle ?? this.actionButtonStyle,
    toggleButtonStyle: toggleButtonStyle ?? this.toggleButtonStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    textFieldStyle: textFieldStyle ?? this.textFieldStyle,
    checkboxStyle: checkboxStyle ?? this.checkboxStyle,
    radioStyle: radioStyle ?? this.radioStyle,
    switchStyle: switchStyle ?? this.switchStyle,
    pickerStyle: pickerStyle ?? this.pickerStyle,
    menuStyle: menuStyle ?? this.menuStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tabStyle: tabStyle ?? this.tabStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listStyle: listStyle ?? this.listStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    badgeStyle: badgeStyle ?? this.badgeStyle,
    statusLightStyle: statusLightStyle ?? this.statusLightStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    tagStyle: tagStyle ?? this.tagStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    inlineAlertStyle: inlineAlertStyle ?? this.inlineAlertStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    illustratedMessageStyle:
        illustratedMessageStyle ?? this.illustratedMessageStyle,
    dropZoneStyle: dropZoneStyle ?? this.dropZoneStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    counterStyle: counterStyle ?? this.counterStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    selectBoxStyle: selectBoxStyle ?? this.selectBoxStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    sliderStyle: sliderStyle ?? this.sliderStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
    statStyle: statStyle ?? this.statStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
    sparklineStyle: sparklineStyle ?? this.sparklineStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    floatingActionButtonStyle:
        floatingActionButtonStyle ?? this.floatingActionButtonStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    followEndStyle: followEndStyle ?? this.followEndStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    swapStyle: swapStyle ?? this.swapStyle,
    animatedRowsStyle: animatedRowsStyle ?? this.animatedRowsStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    pixelLoaderStyle: pixelLoaderStyle ?? this.pixelLoaderStyle,
    promptFieldStyle: promptFieldStyle ?? this.promptFieldStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    workMarkStyle: workMarkStyle ?? this.workMarkStyle,
    arrivingTextStyle: arrivingTextStyle ?? this.arrivingTextStyle,
    codeBlockStyle: codeBlockStyle ?? this.codeBlockStyle,
    soundBarsStyle: soundBarsStyle ?? this.soundBarsStyle,
    valuePickerStyle: valuePickerStyle ?? this.valuePickerStyle,
    actionBarStyle: actionBarStyle ?? this.actionBarStyle,
    confirmStyle: confirmStyle ?? this.confirmStyle,
    boardStyle: boardStyle ?? this.boardStyle,
    imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
  );

  /// Between [a] and [b], for a change of theme that takes a while.
  static SpectrumThemeData lerp(
    SpectrumThemeData a,
    SpectrumThemeData b,
    double t,
  ) => identical(a, b)
      ? a
      : (t < 0.5 ? a : b).copyWith(
          colors: SpectrumColors.lerp(a.colors, b.colors, t),
          textTheme: SpectrumTextTheme.lerp(a.textTheme, b.textTheme, t),
          corners: SpectrumCorners.lerp(a.corners, b.corners, t),
        );

  List<Object?> get _all => [
    colors,
    textTheme,
    corners,
    scale,
    glyphs,
    buttonStyle,
    actionButtonStyle,
    toggleButtonStyle,
    progressStyle,
    textFieldStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    pickerStyle,
    menuStyle,
    popoverStyle,
    tabStyle,
    segmentedStyle,
    dialogStyle,
    cardStyle,
    listStyle,
    listTileStyle,
    toastStyle,
    linkStyle,
    badgeStyle,
    statusLightStyle,
    avatarStyle,
    meterStyle,
    tagStyle,
    tooltipStyle,
    inlineAlertStyle,
    disclosureStyle,
    illustratedMessageStyle,
    dropZoneStyle,
    skeletonStyle,
    counterStyle,
    mediaStyle,
    selectBoxStyle,
    calendarStyle,
    sliderStyle,
    colorPickerStyle,
    tableStyle,
    treeStyle,
    timelineStyle,
    statStyle,
    stepProgressStyle,
    paginationStyle,
    pageDotsStyle,
    ratingStyle,
    toolbarStyle,
    splitViewStyle,
    sectionHeaderStyle,
    sparklineStyle,
    navigationStyle,
    appBarStyle,
    sheetStyle,
    floatingActionButtonStyle,
    commandPaletteStyle,
    followEndStyle,
    swipeActionsStyle,
    reorderableListStyle,
    refreshIndicatorStyle,
    carouselStyle,
    scrollAreaStyle,
    swapStyle,
    animatedRowsStyle,
    chartStyle,
    pixelLoaderStyle,
    promptFieldStyle,
    chatBubbleStyle,
    workMarkStyle,
    arrivingTextStyle,
    codeBlockStyle,
    soundBarsStyle,
    valuePickerStyle,
    actionBarStyle,
    confirmStyle,
    boardStyle,
    imageViewerStyle,
  ];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SpectrumThemeData &&
          setEquals(other.outlinedButtons, outlinedButtons) &&
          listEquals(other._all, _all);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(outlinedButtons),
    Object.hashAll(_all),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<SpectrumColors>('colors', colors))
      ..add(DiagnosticsProperty<SpectrumCorners>('corners', corners))
      ..add(
        IterableProperty<SpectrumButtonVariant>(
          'outlinedButtons',
          outlinedButtons,
          defaultValue: const <SpectrumButtonVariant>{},
        ),
      )
      ..add(EnumProperty<SpectrumScale>('scale', scale, defaultValue: null));
  }
}

/// Gives a subtree Spectrum's theme.
///
/// {@category Theme}
class SpectrumTheme extends StatelessWidget {
  /// The look in [data] for [child].
  const SpectrumTheme({super.key, required this.data, required this.child});

  /// The theme.
  final SpectrumThemeData data;

  /// What wears it.
  final Widget child;

  /// The least targets of Spectrum's parts: 40 by 40 for a finger, as large as
  /// its buttons are drawn, and 24 by 24 for a pointer. A part drawn smaller
  /// takes a tap over that much round it. [SpectrumTheme] declares them unless
  /// a `RawTapTargetScope` over it declares the app's own:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: SpectrumApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets.fallback;

  static final SpectrumThemeData _fallback = SpectrumThemeData.light();

  /// The theme above [context], or the light one when there is none.
  static SpectrumThemeData of(BuildContext context) =>
      maybeOf(context) ?? _fallback;

  /// The theme above [context], or null.
  static SpectrumThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SpectrumScope>()?.data;

  /// [glyph] as the theme in [context] draws it.
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  @override
  Widget build(BuildContext context) {
    final sized = spectrumAt(
      this.data,
      this.data.scale ?? SpectrumScale.of(context),
    );
    // Someone who asks the system for more contrast gets stronger tones.
    final data = MediaQuery.maybeHighContrastOf(context) ?? false
        ? spectrumStrong(sized)
        : sized;
    final themed = _SpectrumScope(
      given: this.data,
      data: data,
      child: SpectrumDefaults(data: data, child: child),
    );
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<SpectrumThemeData>('data', data));
  }
}

/// The words, icons and marks of [data] for what names no style of its own. Not
/// exported.
class SpectrumDefaults extends StatelessWidget {
  /// Sets them for [child].
  const SpectrumDefaults({super.key, required this.data, required this.child});

  /// The theme.
  final SpectrumThemeData data;

  /// What takes them.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = data.colors;
    return IconTheme(
      data: IconThemeData(
        color: colors.body,
        size: 20 * data.textTheme.scale.factor,
        applyTextScaling: true,
      ),
      child: DefaultSelectionStyle(
        cursorColor: colors.body,
        selectionColor: colors.accent[selectionStep(colors)],
        child: DefaultTextStyle(
          style: data.textTheme.ui.m,
          child: RawTypefaceScope.merge(
            typefaces: [data.textTheme.typeface, data.textTheme.codeTypeface],
            child: child,
          ),
        ),
      ),
    );
  }

  /// The step of the accent behind chosen words.
  static int selectionStep(SpectrumColors colors) => colors.isDark ? 500 : 300;
}

class _SpectrumScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _SpectrumScope({
    required this.given,
    required this.data,
    required super.child,
  });

  // As the app gave it.
  final SpectrumThemeData given;

  // At its scale, or its stronger form.
  final SpectrumThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SpectrumTheme(data: given, child: child);

  @override
  bool updateShouldNotify(_SpectrumScope old) =>
      !identical(data, old.data) && data != old.data;
}
