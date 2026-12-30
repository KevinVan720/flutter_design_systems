import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons.dart';
import 'colors.dart';
import 'dye.dart';
import 'effects.dart';
import '../material/merge.dart';
import 'motion.dart';
import 'style.dart';

/// The typeface Polariscope sets its words in, Archivo, bundled with the
/// package.
const String polariscopeFontFamily = 'Archivo';

/// The typeface of code, monospaced: Azeret Mono (OFL), in one weight, with
/// Latin letters and signs. A browser has none of its own to give.
const String polariscopeCodeFontFamily = 'Azeret Mono';

/// The package Archivo comes from.
const String polariscopeFontPackage = 'polariscope_ui';

/// Polariscope's type: an engineering grotesque printed on the plastic.
///
/// {@category Theme}
@immutable
class PolariscopeTextTheme with Diagnosticable {
  /// A text theme of the given styles.
  const PolariscopeTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.label,
    required this.small,
    required this.caption,
  });

  /// Polariscope's type in [colors], set in [fontFamily] (from
  /// [fontPackage]) when given.
  factory PolariscopeTextTheme.from(
    PolariscopeColors colors, {
    String? fontFamily,
    String? fontPackage,
  }) {
    final family = fontFamily ?? polariscopeFontFamily;
    final package = fontFamily == null ? polariscopeFontPackage : fontPackage;
    // The family as Flutter registers it, and no `package:`
    // on the styles: a style keeps its package under another (TextStyle.merge),
    // which would put it before an app's own family.
    final registered = package == null ? family : 'packages/$package/$family';
    TextStyle face(
      double size,
      double line,
      FontWeight weight, {
      double tracking = 0,
      Color? color,
    }) => TextStyle(
      inherit: false,
      fontFamily: registered,
      fontFamilyFallback: rawWithKeySigns(null),
      fontSize: size,
      height: line / size,
      fontWeight: weight,
      fontVariations: [FontVariation.weight(weight.value.toDouble())],
      letterSpacing: tracking * size,
      color: color ?? colors.ink,
      leadingDistribution: TextLeadingDistribution.even,
      decoration: TextDecoration.none,
      textBaseline: TextBaseline.alphabetic,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return PolariscopeTextTheme(
      display: face(28, 34, FontWeight.w600, tracking: -0.02),
      title: face(20, 26, FontWeight.w600, tracking: -0.015),
      heading: face(16.5, 22, FontWeight.w600, tracking: -0.01),
      body: face(15, 22, FontWeight.w400),
      label: face(15, 20, FontWeight.w500),
      small: face(13, 18, FontWeight.w500, color: colors.inkSoft),
      caption: face(
        12,
        16,
        FontWeight.w500,
        tracking: 0.01,
        color: colors.inkSoft,
      ),
    );
  }

  /// A screen's headline.
  final TextStyle display;

  /// A dialog's or a section's title.
  final TextStyle title;

  /// A card's heading.
  final TextStyle heading;

  /// Running text.
  final TextStyle body;

  /// A control's label.
  final TextStyle label;

  /// Supporting text.
  final TextStyle small;

  /// Captions and axis labels.
  final TextStyle caption;

  /// These styles moved from [from]'s colours to [to]'s: a style in one of
  /// [from]'s two text colours takes [to]'s; its size, weight, family and any
  /// other colour stay.
  PolariscopeTextTheme _recoloured(
    PolariscopeColors from,
    PolariscopeColors to,
  ) {
    TextStyle on(TextStyle style, {bool quiet = false}) =>
        switch (style.color) {
          final c when c == from.ink && !(quiet && c == from.inkSoft) =>
            style.copyWith(color: to.ink),
          final c when c == from.inkSoft => style.copyWith(color: to.inkSoft),
          _ => style,
        };
    return PolariscopeTextTheme(
      display: on(display),
      title: on(title),
      heading: on(heading),
      body: on(body),
      label: on(label),
      small: on(small, quiet: true),
      caption: on(caption, quiet: true),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PolariscopeTextTheme &&
      other.display == display &&
      other.title == title &&
      other.heading == heading &&
      other.body == body &&
      other.label == label &&
      other.small == small &&
      other.caption == caption;

  @override
  int get hashCode =>
      Object.hash(display, title, heading, body, label, small, caption);
}

/// The corner radii of Polariscope's parts.
///
/// {@category Theme}
@immutable
class PolariscopeShapes with Diagnosticable {
  /// Radii of the given sizes.
  const PolariscopeShapes({
    this.control = 14,
    this.small = 10,
    this.field = 10,
    this.plate = 18,
    this.dialog = 22,
    this.fullMaxRadius,
  }) : assert(control >= 0),
       assert(small >= 0),
       assert(field >= 0),
       assert(plate >= 0),
       assert(dialog >= 0),
       assert(fullMaxRadius == null || fullMaxRadius >= 0);

  /// Buttons, segmented controls, tab bars, menus, toasts. The parts with a
  /// corner of their own, a tag, a key's cap, a navigation bar, a page's number,
  /// keep theirs in proportion to it.
  final double control;

  /// Small buttons, text buttons.
  final double small;

  /// Text fields and selects.
  final double field;

  /// Cards and sheets.
  final double plate;

  /// Dialogs.
  final double dialog;

  /// The most a round end's corner may be: an icon button's, a chip's, a
  /// badge's, a floating action button's, a calendar's day's and a slide to
  /// confirm's. Null, the look's own: half their height, however tall they are.
  final double? fullMaxRadius;

  @override
  bool operator ==(Object other) =>
      other is PolariscopeShapes &&
      other.control == control &&
      other.small == small &&
      other.field == field &&
      other.plate == plate &&
      other.dialog == dialog &&
      other.fullMaxRadius == fullMaxRadius;

  @override
  int get hashCode =>
      Object.hash(control, small, field, plate, dialog, fullMaxRadius);
}

/// How compact Polariscope's controls stand: ui_core's density.
///
/// {@category Theme}
typedef PolariscopeDensity = RawDensity;

/// Polariscope's theme: its [colors], [textTheme], [shapes], how strongly the
/// material shows ([effects]), the accent [dye] and the glyphs ui_core's
/// parts draw ([glyphs]).
///
/// ```dart
/// PolariscopeApp(
///   theme: PolariscopeThemeData.light(),
///   darkTheme: PolariscopeThemeData.dark(),
///   home: const Today(),
/// )
/// ```
///
/// {@category Theme}
@immutable
class PolariscopeThemeData with Diagnosticable {
  /// A theme of the given parts; Polariscope's own in dark mode where one is
  /// null.
  PolariscopeThemeData({
    PolariscopeColors? colors,
    PolariscopeTextTheme? textTheme,
    this.shapes = const PolariscopeShapes(),
    this.effects = PolariscopeEffects.standard,
    this.dye = PolariscopeDye.clear,
    RawGlyphs? glyphs,
    this.merges = const PolariscopeMerges(),
    this.density = PolariscopeDensity.standard,
    this.motion = const PolariscopeMotion(),
    this.buttonStyle,
    this.primaryButtonStyle,
    this.textButtonStyle,
    this.iconButtonStyle,
    this.toolbarStyle,
    this.fabStyle,
    this.cardStyle,
    this.chartStyle,
    this.donutChartStyle,
    this.gaugeStyle,
    this.heatmapStyle,
    this.navigationStyle,
    this.tableStyle,
    this.dataTableStyle,
    this.splitViewStyle,
    this.pageDotsStyle,
    this.carouselStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.treeViewStyle,
    this.sectionHeaderStyle,
    this.listGroupStyle,
    this.disclosureStyle,
    this.accordionStyle,
    this.avatarStyle,
    this.kbdStyle,
    this.descriptionListStyle,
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
    this.mediaStyle,
    this.statStyle,
    this.chatBubbleStyle,
    this.scrollAreaStyle,
    this.calendarStyle,
    this.datePickerStyle,
    this.timeFieldStyle,
    this.dialogStyle,
    this.textContextMenuStyle,
    this.textFieldStyle,
    this.selectStyle,
    this.badgeStyle,
    this.tagStyle,
    this.bannerStyle,
    this.statusViewStyle,
    this.spinnerStyle,
    this.skeletonStyle,
    this.meterStyle,
    this.refreshStyle,
    this.menuStyle,
    this.numberFieldStyle,
    this.otpFieldStyle,
    this.tagInputStyle,
    this.fileUploadStyle,
    this.linkStyle,
    this.listRowStyle,
    this.dividerStyle,
    this.progressStyle,
    this.menuBarStyle,
    this.appBarStyle,
    this.scaffoldStyle,
    this.breadcrumbStyle,
    this.paginationStyle,
    this.stepProgressStyle,
    this.commandPaletteStyle,
    this.tooltipStyle,
    this.popoverStyle,
    this.sheetStyle,
    this.actionSheetStyle,
    this.tourStyle,
    this.rulerPickerStyle,
    this.dialPickerStyle,
    this.colorPickerStyle,
    this.wheelPickerStyle,
    this.toastStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.sliderStyle,
    this.rangeSliderStyle,
    this.chipStyle,
    this.segmentedStyle,
    this.tabsStyle,
    this.ratingStyle,
    this.toggleGroupStyle,
    this.buttonGroupStyle,
    this.splitButtonStyle,
    this.checkboxGroupStyle,
    this.radioGroupStyle,
  }) : colors = colors ?? const PolariscopeColors.dark(),
       textTheme =
           textTheme ??
           PolariscopeTextTheme.from(colors ?? const PolariscopeColors.dark()),
       glyphs = glyphs ?? polariscopeGlyphs;

  /// The dark field: black plastic lit by its stress; with a [dye], its key
  /// ink is the dye's.
  factory PolariscopeThemeData.dark({
    PolariscopeEffects effects = PolariscopeEffects.standard,
    PolariscopeDye dye = PolariscopeDye.clear,
  }) => PolariscopeThemeData(
    colors: _dyed(const PolariscopeColors.dark(), dye),
    effects: effects,
    dye: dye,
  );

  /// The light field: white plastic coloured by its stress; with a [dye], its
  /// key ink is the dye's.
  factory PolariscopeThemeData.light({
    PolariscopeEffects effects = PolariscopeEffects.standard,
    PolariscopeDye dye = PolariscopeDye.clear,
  }) => PolariscopeThemeData(
    colors: _dyed(const PolariscopeColors.light(), dye),
    effects: effects,
    dye: dye,
  );

  /// The old name of [PolariscopeThemeData.dark].
  @Deprecated(
    'Use PolariscopeThemeData.dark. This was deprecated after polariscope_ui 5.1.1.',
  )
  factory PolariscopeThemeData.night({
    PolariscopeEffects effects,
    PolariscopeDye dye,
  }) = PolariscopeThemeData.dark;

  /// The old name of [PolariscopeThemeData.light].
  @Deprecated(
    'Use PolariscopeThemeData.light. This was deprecated after polariscope_ui 5.1.1.',
  )
  factory PolariscopeThemeData.day({
    PolariscopeEffects effects,
    PolariscopeDye dye,
  }) = PolariscopeThemeData.light;

  /// A theme from a few colours, as [PolariscopeColors.from] makes them. With
  /// a [dye] and no [key], the key ink is the dye's.
  factory PolariscopeThemeData.from({
    required Brightness brightness,
    Color? key,
    Color? onKey,
    Color? stage,
    Color? plate,
    Color? ink,
    Color? danger,
    PolariscopeEffects effects = PolariscopeEffects.standard,
    PolariscopeDye dye = PolariscopeDye.clear,
  }) {
    final dyed = key == null ? dye.inkFor(brightness) : null;
    return PolariscopeThemeData(
      colors: PolariscopeColors.from(
        brightness: brightness,
        key: key ?? dyed?.$1,
        onKey: onKey ?? dyed?.$2,
        stage: stage,
        plate: plate,
        ink: ink,
        danger: danger,
      ),
      effects: effects,
      dye: dye,
    );
  }

  // [colors] with the key ink of [dye]; clear gives back the field's own.
  static PolariscopeColors _dyed(PolariscopeColors colors, PolariscopeDye dye) {
    final dyed = dye.inkFor(colors.brightness);
    final own = colors.isLight
        ? const PolariscopeColors.light()
        : const PolariscopeColors.dark();
    return colors.copyWith(
      key: dyed?.$1 ?? own.key,
      onKey: dyed?.$2 ?? own.onKey,
    );
  }

  /// The palette.
  final PolariscopeColors colors;

  /// The type.
  final PolariscopeTextTheme textTheme;

  /// The corner radii.
  final PolariscopeShapes shapes;

  /// How strongly the material shows.
  final PolariscopeEffects effects;

  /// The accent dyed into the plastic; [PolariscopeDye.clear] for none.
  final PolariscopeDye dye;

  /// The glyphs ui_core's parts draw.
  final RawGlyphs glyphs;

  /// Whether a part inside a piece of plastic (a key in a dialog, a field on
  /// a card, a card on a sheet) is cut from that piece and shows its bands
  /// running on across its outline ([PolariscopeMerge.merge]), or is a piece
  /// of its own laid on it ([PolariscopeMerge.separate]), by kind of part:
  /// the part's widget type, such as `PolariscopeCard`. Every part merges by
  /// default. A [PolariscopeMergeScope] round a part or a subtree comes
  /// first; a part given bands of its own is always a piece of its own, and
  /// so is a part with no piece round it.
  ///
  /// ```dart
  /// final theme = PolariscopeThemeData(
  ///   merges: const PolariscopeMerges(
  ///     byKind: {PolariscopeCard: PolariscopeMerge.separate},
  ///   ),
  /// );
  /// ```
  final PolariscopeMerges merges;

  /// How compact the controls stand: a step down takes 4 from a height and 2
  /// from the room at either side. A size or a padding in a part's style is
  /// taken as it is, and tap targets stay.
  final PolariscopeDensity density;

  /// How fast the plastic answers a touch.
  final PolariscopeMotion motion;

  /// Every [PolariscopeButton]'s style, under its own.
  final PolariscopeStyle? buttonStyle;

  /// Every [PolariscopeButton.primary]'s style, under its own.
  final PolariscopeStyle? primaryButtonStyle;

  /// Every [PolariscopeButton.text]'s style, under its own.
  final PolariscopeStyle? textButtonStyle;

  /// Every [PolariscopeIconButton]'s style, under its own.
  final PolariscopeStyle? iconButtonStyle;

  /// The style of every [PolariscopeToolbar], under its own.
  final PolariscopeStyle? toolbarStyle;

  /// The style of every [PolariscopeFloatingActionButton], under its own.
  final PolariscopeStyle? fabStyle;

  /// The style of every [PolariscopeCard], under its own.
  final PolariscopeStyle? cardStyle;

  /// The style of every [PolariscopeLineChart] and [PolariscopeBarChart] and [PolariscopeScatterChart], under its own.
  final PolariscopeStyle? chartStyle;

  /// The style of every [PolariscopeDonutChart], under its own.
  final PolariscopeStyle? donutChartStyle;

  /// The style of every [PolariscopeGauge], under its own.
  final PolariscopeStyle? gaugeStyle;

  /// The style of every [PolariscopeHeatmap], under its own.
  final PolariscopeStyle? heatmapStyle;

  /// The style of every [PolariscopeNavigationBar] and [PolariscopeNavigationRail], under its own.
  final PolariscopeStyle? navigationStyle;

  /// The style of every [PolariscopeTable], under its own.
  final PolariscopeStyle? tableStyle;

  /// The style of every [PolariscopeDataTable], under its own.
  final PolariscopeStyle? dataTableStyle;

  /// The style of every [PolariscopeSplitView], under its own.
  final PolariscopeStyle? splitViewStyle;

  /// The style of every [PolariscopePageDots], under its own.
  final PolariscopeStyle? pageDotsStyle;

  /// The style of every [PolariscopeCarousel], under its own.
  final PolariscopeStyle? carouselStyle;

  /// The style of every [PolariscopeReorderableList], under its own.
  final PolariscopeStyle? reorderableListStyle;

  /// The style of every [PolariscopeSwipeActions], under its own.
  final PolariscopeStyle? swipeActionsStyle;

  /// The style of every [PolariscopeTree], under its own.
  final PolariscopeStyle? treeViewStyle;

  /// The style of every [PolariscopeSectionHeader], under its own.
  final PolariscopeStyle? sectionHeaderStyle;

  /// The style of every [PolariscopeListGroup], under its own.
  final PolariscopeStyle? listGroupStyle;

  /// The style of every [PolariscopeDisclosure], under its own.
  final PolariscopeStyle? disclosureStyle;

  /// The style of every [PolariscopeAccordion], under its own.
  final PolariscopeStyle? accordionStyle;

  /// The style of every [PolariscopeAvatar], under its own.
  final PolariscopeStyle? avatarStyle;

  /// The style of every [PolariscopeKbd], under its own.
  final PolariscopeStyle? kbdStyle;

  /// The style of every [PolariscopeDescriptionList], under its own.
  final PolariscopeStyle? descriptionListStyle;

  /// The style of every [PolariscopeTimeline], under its own.
  final PolariscopeStyle? timelineStyle;

  /// [PolariscopeSwap].
  final PolariscopeStyle? swapStyle;

  /// [PolariscopeAnimatedRows].
  final PolariscopeStyle? animatedRowsStyle;

  /// [PolariscopeCounter].
  final PolariscopeStyle? counterStyle;

  /// [PolariscopeArrivingText].
  final PolariscopeStyle? arrivingTextStyle;

  /// [PolariscopeFollowEnd].
  final PolariscopeStyle? followEndStyle;

  /// [PolariscopeWorkMark].
  final PolariscopeStyle? workMarkStyle;

  /// [PolariscopeCodeBlock].
  final PolariscopeStyle? codeBlockStyle;

  /// [PolariscopeSoundBars].
  final PolariscopeStyle? soundBarsStyle;

  /// [PolariscopeSlideToConfirm] and [PolariscopeHoldToConfirm].
  final PolariscopeStyle? confirmStyle;

  /// The list of [PolariscopeMentions].
  final PolariscopeStyle? mentionsStyle;

  /// The image viewer ([showPolariscopeImageViewer]).
  final PolariscopeStyle? imageViewerStyle;

  /// A card of [PolariscopeBoard].
  final PolariscopeStyle? boardStyle;

  /// The style of every [PolariscopeMedia], under its own.
  final PolariscopeStyle? mediaStyle;

  /// The style of every [PolariscopeStat], under its own.
  final PolariscopeStyle? statStyle;

  /// The style of every [PolariscopeChatBubble], under its own.
  final PolariscopeStyle? chatBubbleStyle;

  /// The style of every [PolariscopeScrollArea], under its own.
  final PolariscopeStyle? scrollAreaStyle;

  /// The style of every [PolariscopeCalendar], under its own.
  final PolariscopeStyle? calendarStyle;

  /// The style of every [PolariscopeDatePicker] and [PolariscopeDateRangePicker] and [PolariscopeDateTimePicker], under its own.
  final PolariscopeStyle? datePickerStyle;

  /// The style of every [PolariscopeTimeField] and [PolariscopeDateField], under its own.
  final PolariscopeStyle? timeFieldStyle;

  /// The style of every [PolariscopeDialog], under its own.
  final PolariscopeStyle? dialogStyle;

  /// The style of every [PolariscopeTextSelectionMenu], under its own.
  final PolariscopeStyle? textContextMenuStyle;

  /// The style of every [PolariscopeSearchField] and [PolariscopePasswordField] and [PolariscopeCombobox], under its own.
  final PolariscopeStyle? textFieldStyle;

  /// The style of every [PolariscopeSelect], under its own.
  final PolariscopeStyle? selectStyle;

  /// The style of every [PolariscopeBadge], under its own.
  final PolariscopeStyle? badgeStyle;

  /// The style of every [PolariscopeTag], under its own.
  final PolariscopeStyle? tagStyle;

  /// The style of every [PolariscopeBanner], under its own.
  final PolariscopeStyle? bannerStyle;

  /// The style of every [PolariscopeStatusView], under its own.
  final PolariscopeStyle? statusViewStyle;

  /// The style of every [PolariscopeSpinner], under its own.
  final PolariscopeStyle? spinnerStyle;

  /// The style of every [PolariscopeSkeleton], under its own.
  final PolariscopeStyle? skeletonStyle;

  /// The style of every [PolariscopeMeter], under its own.
  final PolariscopeStyle? meterStyle;

  /// The style of every [PolariscopeRefreshIndicator], under its own.
  final PolariscopeStyle? refreshStyle;

  /// The style of every [PolariscopeMenuSurface] and [PolariscopeMenu] and [PolariscopeContextMenu], under its own.
  final PolariscopeStyle? menuStyle;

  /// The style of every [PolariscopeNumberField], under its own.
  final PolariscopeStyle? numberFieldStyle;

  /// The style of every [PolariscopeOtpField], under its own.
  final PolariscopeStyle? otpFieldStyle;

  /// The style of every [PolariscopeTagInput], under its own.
  final PolariscopeStyle? tagInputStyle;

  /// The style of every [PolariscopeFileUpload], under its own.
  final PolariscopeStyle? fileUploadStyle;

  /// The style of every [PolariscopeLink], under its own.
  final PolariscopeStyle? linkStyle;

  /// The style of every [PolariscopeListTile], under its own.
  final PolariscopeStyle? listRowStyle;

  /// The style of every [PolariscopeDivider], under its own.
  final PolariscopeStyle? dividerStyle;

  /// The style of every [PolariscopeProgressBar], under its own.
  final PolariscopeStyle? progressStyle;

  /// The style of every [PolariscopeMenuBar], under its own.
  final PolariscopeStyle? menuBarStyle;

  /// The style of every [PolariscopeAppBar], under its own.
  final PolariscopeStyle? appBarStyle;

  /// The style of every [PolariscopeScaffold], under its own.
  final PolariscopeStyle? scaffoldStyle;

  /// The style of every [PolariscopeBreadcrumb], under its own.
  final PolariscopeStyle? breadcrumbStyle;

  /// The style of every [PolariscopePagination], under its own.
  final PolariscopeStyle? paginationStyle;

  /// The style of every [PolariscopeStepProgress], under its own.
  final PolariscopeStyle? stepProgressStyle;

  /// The style of every [PolariscopeCommandPalette], under its own.
  final PolariscopeStyle? commandPaletteStyle;

  /// The style of every [PolariscopeTooltip], under its own.
  final PolariscopeStyle? tooltipStyle;

  /// The style of every [PolariscopePopover] and [PolariscopeHoverCard], under its own.
  final PolariscopeStyle? popoverStyle;

  /// The style of every [PolariscopeSheet] and [PolariscopeSideSheet], under its own.
  final PolariscopeStyle? sheetStyle;

  /// The style of every [PolariscopeActionSheet], under its own.
  final PolariscopeStyle? actionSheetStyle;

  /// The style of every [PolariscopeTour], under its own.
  final PolariscopeStyle? tourStyle;

  /// The style of every [PolariscopeRulerPicker], under its own.
  final PolariscopeStyle? rulerPickerStyle;

  /// The style of every [PolariscopeDialPicker], under its own.
  final PolariscopeStyle? dialPickerStyle;

  /// The style of every [PolariscopeColorPicker], under its own.
  final PolariscopeStyle? colorPickerStyle;

  /// The style of every [PolariscopeWheelPicker], under its own.
  final PolariscopeStyle? wheelPickerStyle;

  /// The style of every [PolariscopeToaster], under its own.
  final PolariscopeStyle? toastStyle;

  /// The style of every [PolariscopeCheckbox], under its own.
  final PolariscopeStyle? checkboxStyle;

  /// The style of every [PolariscopeRadio], under its own.
  final PolariscopeStyle? radioStyle;

  /// The style of every [PolariscopeSwitch], under its own.
  final PolariscopeStyle? switchStyle;

  /// The style of every [PolariscopeSlider], under its own.
  final PolariscopeStyle? sliderStyle;

  /// The style of every [PolariscopeRangeSlider], under its own.
  final PolariscopeStyle? rangeSliderStyle;

  /// The style of every [PolariscopeChip], under its own.
  final PolariscopeStyle? chipStyle;

  /// The style of every [PolariscopeSegmentedButton], under its own.
  final PolariscopeStyle? segmentedStyle;

  /// The style of every [PolariscopeTabBar], under its own.
  final PolariscopeStyle? tabsStyle;

  /// The style of every [PolariscopeRating], under its own.
  final PolariscopeStyle? ratingStyle;

  /// The style of every [PolariscopeToggleGroup], under its own.
  final PolariscopeStyle? toggleGroupStyle;

  /// The style of every [PolariscopeButtonGroup], under its own.
  final PolariscopeStyle? buttonGroupStyle;

  /// The style of every [PolariscopeSplitButton], under its own.
  final PolariscopeStyle? splitButtonStyle;

  /// The style of every [PolariscopeCheckboxGroup], under its own.
  final PolariscopeStyle? checkboxGroupStyle;

  /// The style of every [PolariscopeRadioGroup], under its own.
  final PolariscopeStyle? radioGroupStyle;

  /// Dark or light.
  Brightness get brightness => colors.brightness;

  /// A copy with the given parts replaced. A new [dye] brings its key ink
  /// unless [colors] are given too. New [colors] with no [textTheme] recolour
  /// the text and keep its sizes, weights and typeface.
  PolariscopeThemeData copyWith({
    PolariscopeColors? colors,
    PolariscopeTextTheme? textTheme,
    PolariscopeShapes? shapes,
    PolariscopeEffects? effects,
    PolariscopeDye? dye,
    RawGlyphs? glyphs,
    PolariscopeMerges? merges,
    PolariscopeDensity? density,
    PolariscopeMotion? motion,
    PolariscopeStyle? buttonStyle,
    PolariscopeStyle? primaryButtonStyle,
    PolariscopeStyle? textButtonStyle,
    PolariscopeStyle? iconButtonStyle,
    PolariscopeStyle? toolbarStyle,
    PolariscopeStyle? fabStyle,
    PolariscopeStyle? cardStyle,
    PolariscopeStyle? chartStyle,
    PolariscopeStyle? donutChartStyle,
    PolariscopeStyle? gaugeStyle,
    PolariscopeStyle? heatmapStyle,
    PolariscopeStyle? navigationStyle,
    PolariscopeStyle? tableStyle,
    PolariscopeStyle? dataTableStyle,
    PolariscopeStyle? splitViewStyle,
    PolariscopeStyle? pageDotsStyle,
    PolariscopeStyle? carouselStyle,
    PolariscopeStyle? reorderableListStyle,
    PolariscopeStyle? swipeActionsStyle,
    PolariscopeStyle? treeViewStyle,
    PolariscopeStyle? sectionHeaderStyle,
    PolariscopeStyle? listGroupStyle,
    PolariscopeStyle? disclosureStyle,
    PolariscopeStyle? accordionStyle,
    PolariscopeStyle? avatarStyle,
    PolariscopeStyle? kbdStyle,
    PolariscopeStyle? descriptionListStyle,
    PolariscopeStyle? timelineStyle,
    PolariscopeStyle? swapStyle,
    PolariscopeStyle? animatedRowsStyle,
    PolariscopeStyle? counterStyle,
    PolariscopeStyle? arrivingTextStyle,
    PolariscopeStyle? followEndStyle,
    PolariscopeStyle? workMarkStyle,
    PolariscopeStyle? codeBlockStyle,
    PolariscopeStyle? soundBarsStyle,
    PolariscopeStyle? confirmStyle,
    PolariscopeStyle? mentionsStyle,
    PolariscopeStyle? imageViewerStyle,
    PolariscopeStyle? boardStyle,
    PolariscopeStyle? mediaStyle,
    PolariscopeStyle? statStyle,
    PolariscopeStyle? chatBubbleStyle,
    PolariscopeStyle? scrollAreaStyle,
    PolariscopeStyle? calendarStyle,
    PolariscopeStyle? datePickerStyle,
    PolariscopeStyle? timeFieldStyle,
    PolariscopeStyle? dialogStyle,
    PolariscopeStyle? textContextMenuStyle,
    PolariscopeStyle? textFieldStyle,
    PolariscopeStyle? selectStyle,
    PolariscopeStyle? badgeStyle,
    PolariscopeStyle? tagStyle,
    PolariscopeStyle? bannerStyle,
    PolariscopeStyle? statusViewStyle,
    PolariscopeStyle? spinnerStyle,
    PolariscopeStyle? skeletonStyle,
    PolariscopeStyle? meterStyle,
    PolariscopeStyle? refreshStyle,
    PolariscopeStyle? menuStyle,
    PolariscopeStyle? numberFieldStyle,
    PolariscopeStyle? otpFieldStyle,
    PolariscopeStyle? tagInputStyle,
    PolariscopeStyle? fileUploadStyle,
    PolariscopeStyle? linkStyle,
    PolariscopeStyle? listRowStyle,
    PolariscopeStyle? dividerStyle,
    PolariscopeStyle? progressStyle,
    PolariscopeStyle? menuBarStyle,
    PolariscopeStyle? appBarStyle,
    PolariscopeStyle? scaffoldStyle,
    PolariscopeStyle? breadcrumbStyle,
    PolariscopeStyle? paginationStyle,
    PolariscopeStyle? stepProgressStyle,
    PolariscopeStyle? commandPaletteStyle,
    PolariscopeStyle? tooltipStyle,
    PolariscopeStyle? popoverStyle,
    PolariscopeStyle? sheetStyle,
    PolariscopeStyle? actionSheetStyle,
    PolariscopeStyle? tourStyle,
    PolariscopeStyle? rulerPickerStyle,
    PolariscopeStyle? dialPickerStyle,
    PolariscopeStyle? colorPickerStyle,
    PolariscopeStyle? wheelPickerStyle,
    PolariscopeStyle? toastStyle,
    PolariscopeStyle? checkboxStyle,
    PolariscopeStyle? radioStyle,
    PolariscopeStyle? switchStyle,
    PolariscopeStyle? sliderStyle,
    PolariscopeStyle? rangeSliderStyle,
    PolariscopeStyle? chipStyle,
    PolariscopeStyle? segmentedStyle,
    PolariscopeStyle? tabsStyle,
    PolariscopeStyle? ratingStyle,
    PolariscopeStyle? toggleGroupStyle,
    PolariscopeStyle? buttonGroupStyle,
    PolariscopeStyle? splitButtonStyle,
    PolariscopeStyle? checkboxGroupStyle,
    PolariscopeStyle? radioGroupStyle,
  }) {
    final palette =
        colors ??
        (dye != null && dye != this.dye ? _dyed(this.colors, dye) : null);
    return PolariscopeThemeData(
      colors: palette ?? this.colors,
      textTheme:
          textTheme ??
          (palette != null && palette != this.colors
              ? this.textTheme._recoloured(this.colors, palette)
              : this.textTheme),
      shapes: shapes ?? this.shapes,
      effects: effects ?? this.effects,
      dye: dye ?? this.dye,
      glyphs: glyphs ?? this.glyphs,
      merges: merges ?? this.merges,
      density: density ?? this.density,
      motion: motion ?? this.motion,
      buttonStyle: buttonStyle ?? this.buttonStyle,
      primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
      textButtonStyle: textButtonStyle ?? this.textButtonStyle,
      iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
      toolbarStyle: toolbarStyle ?? this.toolbarStyle,
      fabStyle: fabStyle ?? this.fabStyle,
      cardStyle: cardStyle ?? this.cardStyle,
      chartStyle: chartStyle ?? this.chartStyle,
      donutChartStyle: donutChartStyle ?? this.donutChartStyle,
      gaugeStyle: gaugeStyle ?? this.gaugeStyle,
      heatmapStyle: heatmapStyle ?? this.heatmapStyle,
      navigationStyle: navigationStyle ?? this.navigationStyle,
      tableStyle: tableStyle ?? this.tableStyle,
      dataTableStyle: dataTableStyle ?? this.dataTableStyle,
      splitViewStyle: splitViewStyle ?? this.splitViewStyle,
      pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
      carouselStyle: carouselStyle ?? this.carouselStyle,
      reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
      swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
      treeViewStyle: treeViewStyle ?? this.treeViewStyle,
      sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
      listGroupStyle: listGroupStyle ?? this.listGroupStyle,
      disclosureStyle: disclosureStyle ?? this.disclosureStyle,
      accordionStyle: accordionStyle ?? this.accordionStyle,
      avatarStyle: avatarStyle ?? this.avatarStyle,
      kbdStyle: kbdStyle ?? this.kbdStyle,
      descriptionListStyle: descriptionListStyle ?? this.descriptionListStyle,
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
      mediaStyle: mediaStyle ?? this.mediaStyle,
      statStyle: statStyle ?? this.statStyle,
      chatBubbleStyle: chatBubbleStyle ?? this.chatBubbleStyle,
      scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
      calendarStyle: calendarStyle ?? this.calendarStyle,
      datePickerStyle: datePickerStyle ?? this.datePickerStyle,
      timeFieldStyle: timeFieldStyle ?? this.timeFieldStyle,
      dialogStyle: dialogStyle ?? this.dialogStyle,
      textContextMenuStyle: textContextMenuStyle ?? this.textContextMenuStyle,
      textFieldStyle: textFieldStyle ?? this.textFieldStyle,
      selectStyle: selectStyle ?? this.selectStyle,
      badgeStyle: badgeStyle ?? this.badgeStyle,
      tagStyle: tagStyle ?? this.tagStyle,
      bannerStyle: bannerStyle ?? this.bannerStyle,
      statusViewStyle: statusViewStyle ?? this.statusViewStyle,
      spinnerStyle: spinnerStyle ?? this.spinnerStyle,
      skeletonStyle: skeletonStyle ?? this.skeletonStyle,
      meterStyle: meterStyle ?? this.meterStyle,
      refreshStyle: refreshStyle ?? this.refreshStyle,
      menuStyle: menuStyle ?? this.menuStyle,
      numberFieldStyle: numberFieldStyle ?? this.numberFieldStyle,
      otpFieldStyle: otpFieldStyle ?? this.otpFieldStyle,
      tagInputStyle: tagInputStyle ?? this.tagInputStyle,
      fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
      linkStyle: linkStyle ?? this.linkStyle,
      listRowStyle: listRowStyle ?? this.listRowStyle,
      dividerStyle: dividerStyle ?? this.dividerStyle,
      progressStyle: progressStyle ?? this.progressStyle,
      menuBarStyle: menuBarStyle ?? this.menuBarStyle,
      appBarStyle: appBarStyle ?? this.appBarStyle,
      scaffoldStyle: scaffoldStyle ?? this.scaffoldStyle,
      breadcrumbStyle: breadcrumbStyle ?? this.breadcrumbStyle,
      paginationStyle: paginationStyle ?? this.paginationStyle,
      stepProgressStyle: stepProgressStyle ?? this.stepProgressStyle,
      commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
      tooltipStyle: tooltipStyle ?? this.tooltipStyle,
      popoverStyle: popoverStyle ?? this.popoverStyle,
      sheetStyle: sheetStyle ?? this.sheetStyle,
      actionSheetStyle: actionSheetStyle ?? this.actionSheetStyle,
      tourStyle: tourStyle ?? this.tourStyle,
      rulerPickerStyle: rulerPickerStyle ?? this.rulerPickerStyle,
      dialPickerStyle: dialPickerStyle ?? this.dialPickerStyle,
      colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
      wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
      toastStyle: toastStyle ?? this.toastStyle,
      checkboxStyle: checkboxStyle ?? this.checkboxStyle,
      radioStyle: radioStyle ?? this.radioStyle,
      switchStyle: switchStyle ?? this.switchStyle,
      sliderStyle: sliderStyle ?? this.sliderStyle,
      rangeSliderStyle: rangeSliderStyle ?? this.rangeSliderStyle,
      chipStyle: chipStyle ?? this.chipStyle,
      segmentedStyle: segmentedStyle ?? this.segmentedStyle,
      tabsStyle: tabsStyle ?? this.tabsStyle,
      ratingStyle: ratingStyle ?? this.ratingStyle,
      toggleGroupStyle: toggleGroupStyle ?? this.toggleGroupStyle,
      buttonGroupStyle: buttonGroupStyle ?? this.buttonGroupStyle,
      splitButtonStyle: splitButtonStyle ?? this.splitButtonStyle,
      checkboxGroupStyle: checkboxGroupStyle ?? this.checkboxGroupStyle,
      radioGroupStyle: radioGroupStyle ?? this.radioGroupStyle,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PolariscopeThemeData &&
      other.colors == colors &&
      other.textTheme == textTheme &&
      other.shapes == shapes &&
      other.effects == effects &&
      other.dye == dye &&
      other.glyphs == glyphs &&
      other.merges == merges &&
      other.density == density &&
      other.motion == motion &&
      other.buttonStyle == buttonStyle &&
      other.primaryButtonStyle == primaryButtonStyle &&
      other.textButtonStyle == textButtonStyle &&
      other.iconButtonStyle == iconButtonStyle &&
      other.checkboxStyle == checkboxStyle &&
      other.radioStyle == radioStyle &&
      other.switchStyle == switchStyle &&
      other.sliderStyle == sliderStyle &&
      other.rangeSliderStyle == rangeSliderStyle &&
      other.chipStyle == chipStyle &&
      other.segmentedStyle == segmentedStyle &&
      other.tabsStyle == tabsStyle &&
      other.ratingStyle == ratingStyle &&
      other.toggleGroupStyle == toggleGroupStyle &&
      other.buttonGroupStyle == buttonGroupStyle &&
      other.splitButtonStyle == splitButtonStyle &&
      other.checkboxGroupStyle == checkboxGroupStyle &&
      other.radioGroupStyle == radioGroupStyle;

  @override
  int get hashCode => Object.hashAll([
    colors,
    textTheme,
    shapes,
    effects,
    dye,
    glyphs,
    merges,
    density,
    motion,
    buttonStyle,
    primaryButtonStyle,
    textButtonStyle,
    iconButtonStyle,
    toolbarStyle,
    fabStyle,
    cardStyle,
    chartStyle,
    donutChartStyle,
    gaugeStyle,
    heatmapStyle,
    navigationStyle,
    tableStyle,
    dataTableStyle,
    splitViewStyle,
    pageDotsStyle,
    carouselStyle,
    reorderableListStyle,
    swipeActionsStyle,
    treeViewStyle,
    sectionHeaderStyle,
    listGroupStyle,
    disclosureStyle,
    accordionStyle,
    avatarStyle,
    kbdStyle,
    descriptionListStyle,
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
    mediaStyle,
    statStyle,
    chatBubbleStyle,
    scrollAreaStyle,
    calendarStyle,
    datePickerStyle,
    timeFieldStyle,
    dialogStyle,
    textContextMenuStyle,
    textFieldStyle,
    selectStyle,
    badgeStyle,
    tagStyle,
    bannerStyle,
    statusViewStyle,
    spinnerStyle,
    skeletonStyle,
    meterStyle,
    refreshStyle,
    menuStyle,
    numberFieldStyle,
    otpFieldStyle,
    tagInputStyle,
    fileUploadStyle,
    linkStyle,
    listRowStyle,
    dividerStyle,
    progressStyle,
    menuBarStyle,
    appBarStyle,
    scaffoldStyle,
    breadcrumbStyle,
    paginationStyle,
    stepProgressStyle,
    commandPaletteStyle,
    tooltipStyle,
    popoverStyle,
    sheetStyle,
    actionSheetStyle,
    tourStyle,
    rulerPickerStyle,
    dialPickerStyle,
    colorPickerStyle,
    wheelPickerStyle,
    toastStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    sliderStyle,
    rangeSliderStyle,
    chipStyle,
    segmentedStyle,
    tabsStyle,
    ratingStyle,
    toggleGroupStyle,
    buttonGroupStyle,
    splitButtonStyle,
    checkboxGroupStyle,
    radioGroupStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<PolariscopeColors>('colors', colors))
      ..add(DiagnosticsProperty<PolariscopeEffects>('effects', effects))
      ..add(DiagnosticsProperty<PolariscopeDye>('dye', dye))
      ..add(
        DiagnosticsProperty<PolariscopeMerges>(
          'merges',
          merges,
          defaultValue: const PolariscopeMerges(),
        ),
      )
      ..add(
        DiagnosticsProperty<PolariscopeDensity>(
          'density',
          density,
          defaultValue: PolariscopeDensity.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<PolariscopeMotion>(
          'motion',
          motion,
          defaultValue: const PolariscopeMotion(),
        ),
      );
  }
}

/// [child] in [data], what a part makes of the theme round it. Not exported.
Widget polariscopePartTheme({
  required PolariscopeThemeData data,
  required Widget child,
}) => PolariscopeTheme._ofPart(data: data, child: child);

/// Where a route opened from [context] takes its themes: outside the part of the
/// look [context] stands in. What a part makes of the theme round it, as for the
/// words on a plate, stays in the part. Not exported.
BuildContext polariscopeThemesFrom(BuildContext context) {
  var from = context;
  context.visitAncestorElements((element) {
    final scope = element.widget;
    if (scope is! PolariscopeTheme) return true;
    if (scope._ofPart) from = element;
    return scope._ofPart;
  });
  return from;
}

/// Gives the parts below it a [PolariscopeThemeData].
///
/// {@category Theme}
class PolariscopeTheme extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  /// Gives [data] to [child].
  const PolariscopeTheme({super.key, required this.data, required super.child})
    : _ofPart = false;

  const PolariscopeTheme._ofPart({required this.data, required super.child})
    : _ofPart = true;

  /// The theme.
  final PolariscopeThemeData data;

  // Whether a part put it round what is in it.
  final bool _ofPart;

  /// Polariscope's minimum tap targets: 32 by 32 for a finger, the height of its small button and its chips, and
  /// 24 by 24 for a pointer. A part drawn smaller (a checkbox's box, a page
  /// dot, a field's key, a wheel's column) takes a tap over that much round
  /// its face; a part drawn at least that size keeps its size and spacing.
  /// [PolariscopeHost] (in [PolariscopeApp]) declares them round the app unless a `RawTapTargetScope` above it
  /// declares the app's own, so an app raises them to a platform's
  /// guideline round its app:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: PolariscopeApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size.square(32));

  static final PolariscopeThemeData _fallback = PolariscopeThemeData();

  /// The nearest theme, or Polariscope's dark theme when there is none.
  static PolariscopeThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PolariscopeTheme>()?.data ??
      _fallback;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      PolariscopeTheme(data: data, child: child);

  @override
  bool updateShouldNotify(PolariscopeTheme oldWidget) => data != oldWidget.data;
}
