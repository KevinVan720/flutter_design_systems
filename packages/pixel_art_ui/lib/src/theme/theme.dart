import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../grid/grid.dart';
import '../grid/motion.dart';
import '../icons/icons.dart';
import 'colors.dart';
import 'style.dart';
import 'text_theme.dart';

/// How much space is around the text in Pixel's controls, for
/// [PixelThemeData.density].
///
/// {@category Theme}
typedef PixelDensity = RawDensity;

/// The theme: the colours, the text styles, the size of a pixel, how much
/// decoration shows, and a style for each kind of component.
///
/// ```dart
/// PixelApp(
///   theme: PixelThemeData.light(),
///   darkTheme: PixelThemeData.dark(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class PixelThemeData with Diagnosticable {
  /// A theme with the given values; what is null is Pixel's own in light mode.
  PixelThemeData({
    PixelColors? colors,
    PixelTextTheme? textTheme,
    this.pixelSize = PixelGrid.defaultArtPixel,
    this.effects = PixelEffects.full,
    PixelRelief? relief,
    this.density = RawDensity.standard,
    this.motion = PixelMotion.standard,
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
    this.chipStyle,
    this.cardStyle,
    this.listTileStyle,
    this.dialogStyle,
    this.toastStyle,
    this.progressStyle,
    this.spinnerStyle,
    this.avatarStyle,
    this.comboboxStyle,
    this.tagInputStyle,
    this.numberFieldStyle,
    this.otpFieldStyle,
    this.fileUploadStyle,
    this.calendarStyle,
    this.datePickerStyle,
    this.timeFieldStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.rulerPickerStyle,
    this.dialPickerStyle,
    this.sheetStyle,
    this.actionSheetStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.tourStyle,
    this.buttonGroupStyle,
    this.toggleGroupStyle,
    this.segmentedStyle,
    this.splitButtonStyle,
    this.linkStyle,
    this.kbdStyle,
    this.toolbarStyle,
    this.disclosureStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.dividerStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.carouselStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.refreshIndicatorStyle,
    this.treeStyle,
    this.timelineStyle,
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
    this.badgeStyle,
    this.mediaStyle,
    this.descriptionListStyle,
    this.bannerStyle,
    this.skeletonStyle,
    this.statusViewStyle,
    this.ratingStyle,
    this.meterStyle,
    this.chartStyle,
    this.statStyle,
    this.chatBubbleStyle,
    this.appBarStyle,
    this.scaffoldStyle,
    this.navigationStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.pageDotsStyle,
    this.menuBarStyle,
    this.commandPaletteStyle,
    this.sectionHeaderStyle,
  }) : colors = colors ?? PixelColors.light(),
       textTheme = textTheme ?? PixelTextTheme.standard(),
       relief = relief ?? effects,
       glyphs = glyphs ?? pixelGlyphs,
       _reference = null;

  PixelThemeData._resolved(PixelThemeData reference, this.textTheme)
    : colors = reference.colors,
      pixelSize = reference.pixelSize,
      effects = reference.effects,
      relief = reference.relief,
      density = reference.density,
      motion = reference.motion,
      glyphs = reference.glyphs,
      buttonStyle = reference.buttonStyle,
      iconButtonStyle = reference.iconButtonStyle,
      textFieldStyle = reference.textFieldStyle,
      checkboxStyle = reference.checkboxStyle,
      radioStyle = reference.radioStyle,
      switchStyle = reference.switchStyle,
      sliderStyle = reference.sliderStyle,
      selectStyle = reference.selectStyle,
      menuStyle = reference.menuStyle,
      tabStyle = reference.tabStyle,
      chipStyle = reference.chipStyle,
      cardStyle = reference.cardStyle,
      listTileStyle = reference.listTileStyle,
      dialogStyle = reference.dialogStyle,
      toastStyle = reference.toastStyle,
      progressStyle = reference.progressStyle,
      spinnerStyle = reference.spinnerStyle,
      avatarStyle = reference.avatarStyle,
      comboboxStyle = reference.comboboxStyle,
      tagInputStyle = reference.tagInputStyle,
      numberFieldStyle = reference.numberFieldStyle,
      otpFieldStyle = reference.otpFieldStyle,
      fileUploadStyle = reference.fileUploadStyle,
      calendarStyle = reference.calendarStyle,
      datePickerStyle = reference.datePickerStyle,
      timeFieldStyle = reference.timeFieldStyle,
      wheelPickerStyle = reference.wheelPickerStyle,
      colorPickerStyle = reference.colorPickerStyle,
      rulerPickerStyle = reference.rulerPickerStyle,
      dialPickerStyle = reference.dialPickerStyle,
      sheetStyle = reference.sheetStyle,
      actionSheetStyle = reference.actionSheetStyle,
      popoverStyle = reference.popoverStyle,
      tooltipStyle = reference.tooltipStyle,
      tourStyle = reference.tourStyle,
      buttonGroupStyle = reference.buttonGroupStyle,
      toggleGroupStyle = reference.toggleGroupStyle,
      segmentedStyle = reference.segmentedStyle,
      splitButtonStyle = reference.splitButtonStyle,
      linkStyle = reference.linkStyle,
      kbdStyle = reference.kbdStyle,
      toolbarStyle = reference.toolbarStyle,
      disclosureStyle = reference.disclosureStyle,
      tableStyle = reference.tableStyle,
      dataTableStyle = reference.dataTableStyle,
      dividerStyle = reference.dividerStyle,
      scrollAreaStyle = reference.scrollAreaStyle,
      splitViewStyle = reference.splitViewStyle,
      carouselStyle = reference.carouselStyle,
      reorderableListStyle = reference.reorderableListStyle,
      swipeActionsStyle = reference.swipeActionsStyle,
      refreshIndicatorStyle = reference.refreshIndicatorStyle,
      treeStyle = reference.treeStyle,
      timelineStyle = reference.timelineStyle,
      swapStyle = reference.swapStyle,
      animatedRowsStyle = reference.animatedRowsStyle,
      counterStyle = reference.counterStyle,
      arrivingTextStyle = reference.arrivingTextStyle,
      followEndStyle = reference.followEndStyle,
      workMarkStyle = reference.workMarkStyle,
      codeBlockStyle = reference.codeBlockStyle,
      soundBarsStyle = reference.soundBarsStyle,
      confirmStyle = reference.confirmStyle,
      mentionsStyle = reference.mentionsStyle,
      imageViewerStyle = reference.imageViewerStyle,
      boardStyle = reference.boardStyle,
      badgeStyle = reference.badgeStyle,
      mediaStyle = reference.mediaStyle,
      descriptionListStyle = reference.descriptionListStyle,
      bannerStyle = reference.bannerStyle,
      skeletonStyle = reference.skeletonStyle,
      statusViewStyle = reference.statusViewStyle,
      ratingStyle = reference.ratingStyle,
      meterStyle = reference.meterStyle,
      chartStyle = reference.chartStyle,
      statStyle = reference.statStyle,
      chatBubbleStyle = reference.chatBubbleStyle,
      appBarStyle = reference.appBarStyle,
      scaffoldStyle = reference.scaffoldStyle,
      navigationStyle = reference.navigationStyle,
      breadcrumbStyle = reference.breadcrumbStyle,
      paginationStyle = reference.paginationStyle,
      stepProgressStyle = reference.stepProgressStyle,
      pageDotsStyle = reference.pageDotsStyle,
      menuBarStyle = reference.menuBarStyle,
      commandPaletteStyle = reference.commandPaletteStyle,
      sectionHeaderStyle = reference.sectionHeaderStyle,
      _reference = reference;

  /// Pixel's own theme in light mode.
  factory PixelThemeData.light({PixelEffects effects = PixelEffects.full}) =>
      PixelThemeData(colors: PixelColors.light(), effects: effects);

  /// Pixel's own theme in dark mode.
  factory PixelThemeData.dark({PixelEffects effects = PixelEffects.full}) =>
      PixelThemeData(colors: PixelColors.dark(), effects: effects);

  /// The old name of [PixelThemeData.light].
  @Deprecated(
    'Use PixelThemeData.light. This was deprecated after pixel_art_ui 5.2.1.',
  )
  factory PixelThemeData.day({PixelEffects effects}) = PixelThemeData.light;

  /// The old name of [PixelThemeData.dark].
  @Deprecated(
    'Use PixelThemeData.dark. This was deprecated after pixel_art_ui 5.2.1.',
  )
  factory PixelThemeData.night({PixelEffects effects}) = PixelThemeData.dark;

  /// A theme from a few colours of your own, as in [PixelColors.from].
  factory PixelThemeData.from({
    required Brightness brightness,
    required Color fill,
    Color? onFill,
    Color? background,
    Color? surface,
    Color? edge,
    Color? text,
    Color? focus,
    PixelEffects effects = PixelEffects.full,
  }) => PixelThemeData(
    colors: PixelColors.from(
      brightness: brightness,
      fill: fill,
      onFill: onFill,
      background: background,
      surface: surface,
      edge: edge,
      text: text,
      focus: focus,
    ),
    effects: effects,
  );

  /// Pixel's own colours, for a list of palettes to choose from.
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'twilight',
    label: 'Twilight',
    swatches: [Color(0xFF4660E6), Color(0xFFFBF6E8), Color(0xFF33265A)],
    darkSwatches: [Color(0xFFFFCC3D), Color(0xFF262F78), Color(0xFF0E1030)],
  );

  /// The colours.
  final PixelColors colors;

  /// The text styles. [PixelTheme.of] gives them in the size for the screen and
  /// for the user's text size.
  final PixelTextTheme textTheme;

  /// The size of an art pixel in logical pixels: 2 by default.
  ///
  /// Everything grows with it, text too: 1.5 is small, 3 is large, and 4 suits
  /// a title screen or a kiosk.
  ///
  /// It is rounded to whole device pixels, so that all art pixels have the same
  /// size.
  final double pixelSize;

  /// How much decoration shows.
  final PixelEffects effects;

  /// How far components stand out, value by value; as in [effects] when you
  /// don't set it. [PixelRelief.asStyle] sets it for one component.
  final PixelRelief relief;

  /// How much space is around the text in a control.
  ///
  /// A step of [PixelDensity.vertical] is one pixel more above and below the
  /// text, a step of [PixelDensity.horizontal] one pixel more on each side. It
  /// doesn't change a [RawStyle.padding] that you set in a style.
  final PixelDensity density;

  /// The timing of animations.
  final PixelMotion motion;

  /// The icons of the components, such as the one to close.
  final RawGlyphs glyphs;

  /// The style of every [PixelButton].
  final PixelStyle? buttonStyle;

  /// The style of every [PixelIconButton].
  final PixelStyle? iconButtonStyle;

  /// The style of every [PixelTextField]. The search, password and number
  /// fields and the combobox use it too.
  final PixelStyle? textFieldStyle;

  /// The style of every [PixelCheckbox] and checkbox group.
  final PixelStyle? checkboxStyle;

  /// The style of every [PixelRadio].
  final PixelStyle? radioStyle;

  /// The style of every [PixelSwitch].
  final PixelStyle? switchStyle;

  /// The style of every [PixelSlider] and range slider.
  final PixelStyle? sliderStyle;

  /// The style of every [PixelSelect].
  final PixelStyle? selectStyle;

  /// The style of every menu: of a select, a menu bar, a context menu and the
  /// menu for selected text.
  final PixelStyle? menuStyle;

  /// The style of every tab in a [PixelTabBar].
  final PixelStyle? tabStyle;

  /// The style of every [PixelChip] and tag.
  final PixelStyle? chipStyle;

  /// The style of every [PixelCard].
  final PixelStyle? cardStyle;

  /// The style of every [PixelListTile].
  final PixelStyle? listTileStyle;

  /// The style of every [PixelDialog].
  final PixelStyle? dialogStyle;

  /// The style of every toast.
  final PixelStyle? toastStyle;

  /// The style of every [PixelProgressBar].
  final PixelStyle? progressStyle;

  /// The style of every [PixelSpinner].
  final PixelStyle? spinnerStyle;

  /// The style of every [PixelAvatar] and avatar group.
  final PixelStyle? avatarStyle;

  /// The style of every combobox.
  final PixelStyle? comboboxStyle;

  /// The style of every tag input.
  final PixelStyle? tagInputStyle;

  /// The style of every number field.
  final PixelStyle? numberFieldStyle;

  /// The style of every field for a one-time code.
  final PixelStyle? otpFieldStyle;

  /// The style of every file upload.
  final PixelStyle? fileUploadStyle;

  /// The style of every calendar.
  final PixelStyle? calendarStyle;

  /// The style of every date picker, and of the date in a date and time picker.
  final PixelStyle? datePickerStyle;

  /// The style of every time field.
  final PixelStyle? timeFieldStyle;

  /// The style of every wheel picker.
  final PixelStyle? wheelPickerStyle;

  /// The style of every colour picker.
  final PixelStyle? colorPickerStyle;

  /// The style of every ruler picker.
  final PixelStyle? rulerPickerStyle;

  /// The style of every dial picker.
  final PixelStyle? dialPickerStyle;

  /// The style of every bottom sheet and side sheet.
  final PixelStyle? sheetStyle;

  /// The style of every action sheet.
  final PixelStyle? actionSheetStyle;

  /// The style of every popover and hover card.
  final PixelStyle? popoverStyle;

  /// The style of every tooltip.
  final PixelStyle? tooltipStyle;

  /// The style of every card of a tour.
  final PixelStyle? tourStyle;

  /// The style of every button group.
  final PixelStyle? buttonGroupStyle;

  /// The style of every toggle group.
  final PixelStyle? toggleGroupStyle;

  /// The style of every segmented button.
  final PixelStyle? segmentedStyle;

  /// The style of every split button.
  final PixelStyle? splitButtonStyle;

  /// The style of every link.
  final PixelStyle? linkStyle;

  /// The style of every key, as in a keyboard shortcut.
  final PixelStyle? kbdStyle;

  /// The style of every toolbar.
  final PixelStyle? toolbarStyle;

  /// The style of every disclosure and accordion.
  final PixelStyle? disclosureStyle;

  /// The style of every table.
  final PixelStyle? tableStyle;

  /// The style of every data table.
  final PixelStyle? dataTableStyle;

  /// The style of every [PixelDivider].
  final PixelStyle? dividerStyle;

  /// The style of every scroll area.
  final PixelStyle? scrollAreaStyle;

  /// The style of every split view.
  final PixelStyle? splitViewStyle;

  /// The style of every carousel.
  final PixelStyle? carouselStyle;

  /// The style of every reorderable list.
  final PixelStyle? reorderableListStyle;

  /// The style of every list with swipe actions.
  final PixelStyle? swipeActionsStyle;

  /// The style of every refresh indicator.
  final PixelStyle? refreshIndicatorStyle;

  /// The style of every tree.
  final PixelStyle? treeStyle;

  /// The style of every timeline.
  final PixelStyle? timelineStyle;

  /// The style of every [PixelSwap].
  final PixelStyle? swapStyle;

  /// The style of every [PixelAnimatedRows].
  final PixelStyle? animatedRowsStyle;

  /// The style of every [PixelCounter].
  final PixelStyle? counterStyle;

  /// The style of every [PixelArrivingText].
  final PixelStyle? arrivingTextStyle;

  /// The style of every [PixelFollowEnd].
  final PixelStyle? followEndStyle;

  /// The style of every [PixelWorkMark].
  final PixelStyle? workMarkStyle;

  /// The style of every [PixelCodeBlock].
  final PixelStyle? codeBlockStyle;

  /// The style of every [PixelSoundBars].
  final PixelStyle? soundBarsStyle;

  /// The style of every [PixelSlideToConfirm] and [PixelHoldToConfirm].
  final PixelStyle? confirmStyle;

  /// The style of the list of [PixelMentions], over [menuStyle].
  final PixelStyle? mentionsStyle;

  /// The style of the image viewer ([showPixelImageViewer]).
  ///
  /// Uses only `backgroundColor`, `foregroundColor` for the title and
  /// `sideColor` for the line under the bar.
  final PixelStyle? imageViewerStyle;

  /// The style of every card on a [PixelBoard].
  final PixelStyle? boardStyle;

  /// The style of every badge.
  final PixelStyle? badgeStyle;

  /// The style of every media frame.
  final PixelStyle? mediaStyle;

  /// The style of every description list.
  final PixelStyle? descriptionListStyle;

  /// The style of every banner.
  final PixelStyle? bannerStyle;

  /// The style of every skeleton.
  final PixelStyle? skeletonStyle;

  /// The style of every status view.
  final PixelStyle? statusViewStyle;

  /// The style of every rating.
  final PixelStyle? ratingStyle;

  /// The style of every meter and gauge.
  final PixelStyle? meterStyle;

  /// The style of every chart.
  final PixelStyle? chartStyle;

  /// The style of every stat.
  final PixelStyle? statStyle;

  /// The style of every chat bubble.
  final PixelStyle? chatBubbleStyle;

  /// The style of every app bar.
  final PixelStyle? appBarStyle;

  /// The style of every scaffold.
  final PixelStyle? scaffoldStyle;

  /// The style of every navigation bar and navigation rail.
  final PixelStyle? navigationStyle;

  /// The style of every breadcrumb.
  final PixelStyle? breadcrumbStyle;

  /// The style of every pagination.
  final PixelStyle? paginationStyle;

  /// The style of every step progress.
  final PixelStyle? stepProgressStyle;

  /// The style of every row of page dots.
  final PixelStyle? pageDotsStyle;

  /// The style of every menu bar.
  final PixelStyle? menuBarStyle;

  /// The style of every command palette.
  final PixelStyle? commandPaletteStyle;

  /// The style of every section header.
  final PixelStyle? sectionHeaderStyle;

  final PixelThemeData? _reference;

  /// Light or dark.
  Brightness get brightness => colors.brightness;

  /// The theme as you gave it, before [PixelTheme.of] changed the size of the
  /// text.
  PixelThemeData get reference => _reference ?? this;

  /// A copy with the given values replaced. New [effects] also replace the
  /// [relief], unless you give one too.
  PixelThemeData copyWith({
    PixelColors? colors,
    PixelTextTheme? textTheme,
    double? pixelSize,
    PixelEffects? effects,
    PixelRelief? relief,
    PixelDensity? density,
    PixelMotion? motion,
    RawGlyphs? glyphs,
    PixelStyle? buttonStyle,
    PixelStyle? iconButtonStyle,
    PixelStyle? textFieldStyle,
    PixelStyle? checkboxStyle,
    PixelStyle? radioStyle,
    PixelStyle? switchStyle,
    PixelStyle? sliderStyle,
    PixelStyle? selectStyle,
    PixelStyle? menuStyle,
    PixelStyle? tabStyle,
    PixelStyle? chipStyle,
    PixelStyle? cardStyle,
    PixelStyle? listTileStyle,
    PixelStyle? dialogStyle,
    PixelStyle? toastStyle,
    PixelStyle? progressStyle,
    PixelStyle? spinnerStyle,
    PixelStyle? avatarStyle,
    PixelStyle? comboboxStyle,
    PixelStyle? tagInputStyle,
    PixelStyle? numberFieldStyle,
    PixelStyle? otpFieldStyle,
    PixelStyle? fileUploadStyle,
    PixelStyle? calendarStyle,
    PixelStyle? datePickerStyle,
    PixelStyle? timeFieldStyle,
    PixelStyle? wheelPickerStyle,
    PixelStyle? colorPickerStyle,
    PixelStyle? rulerPickerStyle,
    PixelStyle? dialPickerStyle,
    PixelStyle? sheetStyle,
    PixelStyle? actionSheetStyle,
    PixelStyle? popoverStyle,
    PixelStyle? tooltipStyle,
    PixelStyle? tourStyle,
    PixelStyle? buttonGroupStyle,
    PixelStyle? toggleGroupStyle,
    PixelStyle? segmentedStyle,
    PixelStyle? splitButtonStyle,
    PixelStyle? linkStyle,
    PixelStyle? kbdStyle,
    PixelStyle? toolbarStyle,
    PixelStyle? disclosureStyle,
    PixelStyle? tableStyle,
    PixelStyle? dataTableStyle,
    PixelStyle? dividerStyle,
    PixelStyle? scrollAreaStyle,
    PixelStyle? splitViewStyle,
    PixelStyle? carouselStyle,
    PixelStyle? reorderableListStyle,
    PixelStyle? swipeActionsStyle,
    PixelStyle? refreshIndicatorStyle,
    PixelStyle? treeStyle,
    PixelStyle? timelineStyle,
    PixelStyle? swapStyle,
    PixelStyle? animatedRowsStyle,
    PixelStyle? counterStyle,
    PixelStyle? arrivingTextStyle,
    PixelStyle? followEndStyle,
    PixelStyle? workMarkStyle,
    PixelStyle? codeBlockStyle,
    PixelStyle? soundBarsStyle,
    PixelStyle? confirmStyle,
    PixelStyle? mentionsStyle,
    PixelStyle? imageViewerStyle,
    PixelStyle? boardStyle,
    PixelStyle? badgeStyle,
    PixelStyle? mediaStyle,
    PixelStyle? descriptionListStyle,
    PixelStyle? bannerStyle,
    PixelStyle? skeletonStyle,
    PixelStyle? statusViewStyle,
    PixelStyle? ratingStyle,
    PixelStyle? meterStyle,
    PixelStyle? chartStyle,
    PixelStyle? statStyle,
    PixelStyle? chatBubbleStyle,
    PixelStyle? appBarStyle,
    PixelStyle? scaffoldStyle,
    PixelStyle? navigationStyle,
    PixelStyle? breadcrumbStyle,
    PixelStyle? paginationStyle,
    PixelStyle? stepProgressStyle,
    PixelStyle? pageDotsStyle,
    PixelStyle? menuBarStyle,
    PixelStyle? commandPaletteStyle,
    PixelStyle? sectionHeaderStyle,
  }) => PixelThemeData(
    colors: colors ?? this.colors,
    textTheme: textTheme ?? reference.textTheme,
    pixelSize: pixelSize ?? this.pixelSize,
    effects: effects ?? this.effects,
    relief: relief ?? (effects == null ? this.relief : null),
    density: density ?? this.density,
    motion: motion ?? this.motion,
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
    chipStyle: chipStyle ?? this.chipStyle,
    cardStyle: cardStyle ?? this.cardStyle,
    listTileStyle: listTileStyle ?? this.listTileStyle,
    dialogStyle: dialogStyle ?? this.dialogStyle,
    toastStyle: toastStyle ?? this.toastStyle,
    progressStyle: progressStyle ?? this.progressStyle,
    spinnerStyle: spinnerStyle ?? this.spinnerStyle,
    avatarStyle: avatarStyle ?? this.avatarStyle,
    comboboxStyle: comboboxStyle ?? this.comboboxStyle,
    tagInputStyle: tagInputStyle ?? this.tagInputStyle,
    numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
    otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
    fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
    calendarStyle: calendarStyle ?? this.calendarStyle,
    datePickerStyle: datePickerStyle ?? this.datePickerStyle,
    timeFieldStyle: timeFieldStyle ?? this.timeFieldStyle,
    wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
    colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
    rulerPickerStyle: rulerPickerStyle ?? this.rulerPickerStyle,
    dialPickerStyle: dialPickerStyle ?? this.dialPickerStyle,
    sheetStyle: sheetStyle ?? this.sheetStyle,
    actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
    popoverStyle: popoverStyle ?? this.popoverStyle,
    tooltipStyle: tooltipStyle ?? this.tooltipStyle,
    tourStyle: tourStyle ?? this.tourStyle,
    buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
    toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
    segmentedStyle: segmentedStyle ?? this.segmentedStyle,
    splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
    linkStyle: linkStyle ?? this.linkStyle,
    kbdStyle: kbdStyle ?? this.kbdStyle,
    toolbarStyle: toolbarStyle ?? this.toolbarStyle,
    disclosureStyle: disclosureStyle ?? this.disclosureStyle,
    tableStyle: tableStyle ?? this.tableStyle,
    dataTableStyle: dataTableStyle ?? this.dataTableStyle,
    dividerStyle: dividerStyle ?? this.dividerStyle,
    scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
    splitViewStyle: splitViewStyle ?? this.splitViewStyle,
    carouselStyle: carouselStyle ?? this.carouselStyle,
    reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
    swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
    refreshIndicatorStyle: refreshIndicatorStyle ?? this.refreshIndicatorStyle,
    treeStyle: treeStyle ?? this.treeStyle,
    timelineStyle: timelineStyle ?? this.timelineStyle,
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
    badgeStyle: badgeStyle ?? this.badgeStyle,
    mediaStyle: mediaStyle ?? this.mediaStyle,
    descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
    bannerStyle: bannerStyle ?? this.bannerStyle,
    skeletonStyle: skeletonStyle ?? this.skeletonStyle,
    statusViewStyle: statusViewStyle ?? this.statusViewStyle,
    ratingStyle: ratingStyle ?? this.ratingStyle,
    meterStyle: meterStyle ?? this.meterStyle,
    chartStyle: chartStyle ?? this.chartStyle,
    statStyle: statStyle ?? this.statStyle,
    chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
    appBarStyle: appBarStyle ?? this.appBarStyle,
    scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
    navigationStyle: navigationStyle ?? this.navigationStyle,
    breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
    paginationStyle: paginationStyle ?? this.paginationStyle,
    stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
    pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
    menuBarStyle: menuBarStyle ?? this.menuBarStyle,
    commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
    sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
  );

  /// [a] up to the middle, then [b]; two themes are never mixed.
  static PixelThemeData lerp(PixelThemeData a, PixelThemeData b, double t) =>
      t < 0.5 ? a : b;

  @override
  bool operator ==(Object other) =>
      other is PixelThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.pixelSize == pixelSize &&
      other.effects == effects &&
      other.relief == relief &&
      other.density == density &&
      other.motion == motion &&
      other.glyphs == glyphs &&
      other.buttonStyle == buttonStyle &&
      other.iconButtonStyle == iconButtonStyle &&
      other.textFieldStyle == textFieldStyle &&
      other.checkboxStyle == checkboxStyle &&
      other.radioStyle == radioStyle &&
      other.switchStyle == switchStyle &&
      other.sliderStyle == sliderStyle &&
      other.selectStyle == selectStyle &&
      other.menuStyle == menuStyle &&
      other.tabStyle == tabStyle &&
      other.chipStyle == chipStyle &&
      other.cardStyle == cardStyle &&
      other.listTileStyle == listTileStyle &&
      other.dialogStyle == dialogStyle &&
      other.toastStyle == toastStyle &&
      other.progressStyle == progressStyle &&
      other.spinnerStyle == spinnerStyle &&
      other.avatarStyle == avatarStyle &&
      other.comboboxStyle == comboboxStyle &&
      other.tagInputStyle == tagInputStyle &&
      other.numberFieldStyle == numberFieldStyle &&
      other.otpFieldStyle == otpFieldStyle &&
      other.fileUploadStyle == fileUploadStyle &&
      other.calendarStyle == calendarStyle &&
      other.datePickerStyle == datePickerStyle &&
      other.timeFieldStyle == timeFieldStyle &&
      other.wheelPickerStyle == wheelPickerStyle &&
      other.colorPickerStyle == colorPickerStyle &&
      other.rulerPickerStyle == rulerPickerStyle &&
      other.dialPickerStyle == dialPickerStyle &&
      other.sheetStyle == sheetStyle &&
      other.actionSheetStyle == actionSheetStyle &&
      other.popoverStyle == popoverStyle &&
      other.tooltipStyle == tooltipStyle &&
      other.tourStyle == tourStyle &&
      other.buttonGroupStyle == buttonGroupStyle &&
      other.toggleGroupStyle == toggleGroupStyle &&
      other.segmentedStyle == segmentedStyle &&
      other.splitButtonStyle == splitButtonStyle &&
      other.linkStyle == linkStyle &&
      other.kbdStyle == kbdStyle &&
      other.toolbarStyle == toolbarStyle &&
      other.disclosureStyle == disclosureStyle &&
      other.tableStyle == tableStyle &&
      other.dataTableStyle == dataTableStyle &&
      other.dividerStyle == dividerStyle &&
      other.scrollAreaStyle == scrollAreaStyle &&
      other.splitViewStyle == splitViewStyle &&
      other.carouselStyle == carouselStyle &&
      other.reorderableListStyle == reorderableListStyle &&
      other.swipeActionsStyle == swipeActionsStyle &&
      other.refreshIndicatorStyle == refreshIndicatorStyle &&
      other.treeStyle == treeStyle &&
      other.timelineStyle == timelineStyle &&
      other.swapStyle == swapStyle &&
      other.animatedRowsStyle == animatedRowsStyle &&
      other.counterStyle == counterStyle &&
      other.arrivingTextStyle == arrivingTextStyle &&
      other.followEndStyle == followEndStyle &&
      other.workMarkStyle == workMarkStyle &&
      other.codeBlockStyle == codeBlockStyle &&
      other.soundBarsStyle == soundBarsStyle &&
      other.confirmStyle == confirmStyle &&
      other.mentionsStyle == mentionsStyle &&
      other.imageViewerStyle == imageViewerStyle &&
      other.boardStyle == boardStyle &&
      other.badgeStyle == badgeStyle &&
      other.mediaStyle == mediaStyle &&
      other.descriptionListStyle == descriptionListStyle &&
      other.bannerStyle == bannerStyle &&
      other.skeletonStyle == skeletonStyle &&
      other.statusViewStyle == statusViewStyle &&
      other.ratingStyle == ratingStyle &&
      other.meterStyle == meterStyle &&
      other.chartStyle == chartStyle &&
      other.statStyle == statStyle &&
      other.chatBubbleStyle == chatBubbleStyle &&
      other.appBarStyle == appBarStyle &&
      other.scaffoldStyle == scaffoldStyle &&
      other.navigationStyle == navigationStyle &&
      other.breadcrumbStyle == breadcrumbStyle &&
      other.paginationStyle == paginationStyle &&
      other.stepProgressStyle == stepProgressStyle &&
      other.pageDotsStyle == pageDotsStyle &&
      other.menuBarStyle == menuBarStyle &&
      other.commandPaletteStyle == commandPaletteStyle &&
      other.sectionHeaderStyle == sectionHeaderStyle;

  @override
  int get hashCode => Object.hashAll([
    colors,
    textTheme,
    pixelSize,
    effects,
    relief,
    density,
    motion,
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
    chipStyle,
    cardStyle,
    listTileStyle,
    dialogStyle,
    toastStyle,
    progressStyle,
    spinnerStyle,
    avatarStyle,
    comboboxStyle,
    tagInputStyle,
    numberFieldStyle,
    otpFieldStyle,
    fileUploadStyle,
    calendarStyle,
    datePickerStyle,
    timeFieldStyle,
    wheelPickerStyle,
    colorPickerStyle,
    rulerPickerStyle,
    dialPickerStyle,
    sheetStyle,
    actionSheetStyle,
    popoverStyle,
    tooltipStyle,
    tourStyle,
    buttonGroupStyle,
    toggleGroupStyle,
    segmentedStyle,
    splitButtonStyle,
    linkStyle,
    kbdStyle,
    toolbarStyle,
    disclosureStyle,
    tableStyle,
    dataTableStyle,
    dividerStyle,
    scrollAreaStyle,
    splitViewStyle,
    carouselStyle,
    reorderableListStyle,
    swipeActionsStyle,
    refreshIndicatorStyle,
    treeStyle,
    timelineStyle,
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
    badgeStyle,
    mediaStyle,
    descriptionListStyle,
    bannerStyle,
    skeletonStyle,
    statusViewStyle,
    ratingStyle,
    meterStyle,
    chartStyle,
    statStyle,
    chatBubbleStyle,
    appBarStyle,
    scaffoldStyle,
    navigationStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    pageDotsStyle,
    menuBarStyle,
    commandPaletteStyle,
    sectionHeaderStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PixelColors>('colors', colors))
      ..add(
        DoubleProperty(
          'pixelSize',
          pixelSize,
          defaultValue: PixelGrid.defaultArtPixel,
        ),
      )
      ..add(EnumProperty<PixelEffects>('effects', effects))
      ..add(
        DiagnosticsProperty<PixelRelief>(
          'relief',
          relief,
          defaultValue: effects,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelDensity>(
          'density',
          density,
          defaultValue: RawDensity.standard,
        ),
      )
      ..add(DiagnosticsProperty<PixelMotion>('motion', motion))
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'buttonStyle',
          buttonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'iconButtonStyle',
          iconButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'textFieldStyle',
          textFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'checkboxStyle',
          checkboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'radioStyle',
          radioStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'switchStyle',
          switchStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'sliderStyle',
          sliderStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'selectStyle',
          selectStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'menuStyle',
          menuStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tabStyle',
          tabStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'chipStyle',
          chipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'cardStyle',
          cardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'listTileStyle',
          listTileStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'dialogStyle',
          dialogStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'toastStyle',
          toastStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'progressStyle',
          progressStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'spinnerStyle',
          spinnerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'avatarStyle',
          avatarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'comboboxStyle',
          comboboxStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tagInputStyle',
          tagInputStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'numberFieldStyle',
          numberFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'otpFieldStyle',
          otpFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'fileUploadStyle',
          fileUploadStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'calendarStyle',
          calendarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'datePickerStyle',
          datePickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'timeFieldStyle',
          timeFieldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'wheelPickerStyle',
          wheelPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'colorPickerStyle',
          colorPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'rulerPickerStyle',
          rulerPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'dialPickerStyle',
          dialPickerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'sheetStyle',
          sheetStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'actionSheetStyle',
          actionSheetStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'popoverStyle',
          popoverStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tooltipStyle',
          tooltipStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tourStyle',
          tourStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'buttonGroupStyle',
          buttonGroupStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'toggleGroupStyle',
          toggleGroupStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'segmentedStyle',
          segmentedStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'splitButtonStyle',
          splitButtonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'linkStyle',
          linkStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'kbdStyle',
          kbdStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'toolbarStyle',
          toolbarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'disclosureStyle',
          disclosureStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'tableStyle',
          tableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'dataTableStyle',
          dataTableStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'dividerStyle',
          dividerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'scrollAreaStyle',
          scrollAreaStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'splitViewStyle',
          splitViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'carouselStyle',
          carouselStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'reorderableListStyle',
          reorderableListStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'swipeActionsStyle',
          swipeActionsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'refreshIndicatorStyle',
          refreshIndicatorStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'treeStyle',
          treeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'timelineStyle',
          timelineStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'swapStyle',
          swapStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'animatedRowsStyle',
          animatedRowsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'counterStyle',
          counterStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'arrivingTextStyle',
          arrivingTextStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'followEndStyle',
          followEndStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'workMarkStyle',
          workMarkStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'codeBlockStyle',
          codeBlockStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'soundBarsStyle',
          soundBarsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'confirmStyle',
          confirmStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'mentionsStyle',
          mentionsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'imageViewerStyle',
          imageViewerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'boardStyle',
          boardStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'badgeStyle',
          badgeStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'mediaStyle',
          mediaStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'descriptionListStyle',
          descriptionListStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'bannerStyle',
          bannerStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'skeletonStyle',
          skeletonStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'statusViewStyle',
          statusViewStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'ratingStyle',
          ratingStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'meterStyle',
          meterStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'chartStyle',
          chartStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'statStyle',
          statStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'chatBubbleStyle',
          chatBubbleStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'appBarStyle',
          appBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'scaffoldStyle',
          scaffoldStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'navigationStyle',
          navigationStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'breadcrumbStyle',
          breadcrumbStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'paginationStyle',
          paginationStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'stepProgressStyle',
          stepProgressStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'pageDotsStyle',
          pageDotsStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'menuBarStyle',
          menuBarStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'commandPaletteStyle',
          commandPaletteStyle,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<PixelStyle>(
          'sectionHeaderStyle',
          sectionHeaderStyle,
          defaultValue: null,
        ),
      );
  }
}

/// Gives Pixel's theme to [child], with its text style, icons and selection
/// colours.
///
/// The theme's text styles are already in the user's text size, so
/// `MediaQuery.textScalerOf` is always 1 below it; read [textScaleOf] instead.
///
/// {@category Theme}
class PixelTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const PixelTheme({super.key, required this.data, required this.child});

  /// The theme.
  final PixelThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  /// The smallest area of a control that can be pressed: 32 by 32 with a
  /// finger, 24 by 24 with a mouse.
  ///
  /// For larger ones, put a `RawTapTargetScope` of your own above the theme:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: PixelApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size.square(32));

  /// The theme above [context]; the light one when there is none.
  static PixelThemeData of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<_PixelThemeScope>()
          ?.resolved ??
      _fallback(context);

  static PixelThemeData _fallback(BuildContext context) {
    final base = PixelThemeData.light();
    return PixelThemeData._resolved(
      base,
      base.textTheme.resolve(
        PixelGrid.of(context),
        1,
        locale: Localizations.maybeLocaleOf(context),
      ),
    );
  }

  /// How much larger or smaller the user has set the text, such as 1.5. Use it
  /// for what isn't text but grows with it.
  static double textScaleOf(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_PixelThemeScope>()?.scale ??
          1) *
      MediaQuery.textScalerOf(context).scale(20) /
      20;

  /// The icon [glyph] of the theme above [context].
  static Widget glyph(BuildContext context, RawGlyph glyph) =>
      of(context).glyphs.build(context, glyph);

  /// The theme above [context], or null.
  static PixelThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PixelThemeScope>()?.resolved;

  /// Limits the text in [child] to [maxScaleFactor] times its usual size, where
  /// there is no space for larger text, such as in a navigation bar.
  ///
  /// It does for Pixel what `MediaQuery.withClampedTextScaling` does for other
  /// apps.
  static Widget withClampedTextScaling({
    Key? key,
    double maxScaleFactor = double.infinity,
    required Widget child,
  }) =>
      _ClampedTextScale(key: key, maxScaleFactor: maxScaleFactor, child: child);

  @override
  Widget build(BuildContext context) {
    // A theme inside another keeps the outer one's scale.
    return _scoped(
      context,
      data.reference,
      PixelTheme.textScaleOf(context),
      child,
    );
  }

  static Widget _scoped(
    BuildContext context,
    PixelThemeData reference,
    double scale,
    Widget child,
  ) {
    final media = MediaQuery.of(context);
    final grid = PixelGrid(
      artPixel: reference.pixelSize,
      devicePixelRatio: media.devicePixelRatio,
    );
    final locale = Localizations.maybeLocaleOf(context);
    final resolved = PixelThemeData._resolved(
      reference,
      reference.textTheme.resolve(grid, scale, locale: locale),
    );
    final colors = reference.colors;
    final themed = _PixelThemeScope(
      resolved: resolved,
      scale: scale,
      child: PixelGridScope(
        grid: grid,
        child: MediaQuery(
          data: media.copyWith(textScaler: TextScaler.noScaling),
          child: IconTheme.merge(
            data: IconThemeData(color: colors.text, size: grid.art(12)),
            child: DefaultSelectionStyle(
              cursorColor: colors.text,
              selectionColor: colors.selection,
              child: DefaultTextStyle(
                style: resolved.textTheme.body.copyWith(color: colors.text),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
    // Pixel's floors, unless the app declared its own.
    return RawTapTargets.maybeOf(context) == null
        ? RawTapTargetScope(targets: tapTargets, child: themed)
        : themed;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelThemeData>('data', data));
  }
}

class _PixelThemeScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _PixelThemeScope({
    required this.resolved,
    required this.scale,
    required super.child,
  });

  final PixelThemeData resolved;

  // The text scale the ladder was resolved at.
  final double scale;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      PixelTheme(data: resolved.reference, child: child);

  @override
  bool updateShouldNotify(_PixelThemeScope oldWidget) =>
      oldWidget.resolved != resolved || oldWidget.scale != scale;
}

class _ClampedTextScale extends StatelessWidget {
  const _ClampedTextScale({
    super.key,
    required this.maxScaleFactor,
    required this.child,
  });

  final double maxScaleFactor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final outer = context
        .dependOnInheritedWidgetOfExactType<_PixelThemeScope>();
    if (outer == null || outer.scale <= maxScaleFactor) return child;
    return PixelTheme._scoped(
      context,
      outer.resolved.reference,
      maxScaleFactor,
      child,
    );
  }
}
