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

/// Polariscope's typeface: Archivo.
const String polariscopeFontFamily = 'Archivo';

/// The typeface for code: Azeret Mono, in one weight, with Latin letters and
/// signs.
const String polariscopeCodeFontFamily = 'Azeret Mono';

/// The package with the typefaces.
const String polariscopeFontPackage = 'polariscope_ui';

/// Polariscope's text styles: Archivo in seven roles.
///
/// {@category Theme}
@immutable
class PolariscopeTextTheme with Diagnosticable {
  /// Text styles with every value given.
  const PolariscopeTextTheme({
    required this.display,
    required this.title,
    required this.heading,
    required this.body,
    required this.label,
    required this.small,
    required this.caption,
  });

  /// Polariscope's styles in [colors]' text colours. [fontFamily] (from
  /// [fontPackage]) sets another typeface.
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

  /// The title of a screen.
  final TextStyle display;

  /// The title of a dialog or a section.
  final TextStyle title;

  /// The heading of a card.
  final TextStyle heading;

  /// Running text.
  final TextStyle body;

  /// The text of buttons and other controls.
  final TextStyle label;

  /// Quieter text, such as a help text.
  final TextStyle small;

  /// The smallest text, such as on the scale of a chart.
  final TextStyle caption;

  /// These styles with [from]'s two text colours replaced by [to]'s. Everything
  /// else stays.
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

/// The corner radii of Polariscope's components.
///
/// {@category Theme}
@immutable
class PolariscopeShapes with Diagnosticable {
  /// Corners with the given radii.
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

  /// Buttons, segmented controls, tab bars, menus and toasts.
  ///
  /// Tags, keys, navigation bars and page numbers have corners in proportion to
  /// it.
  final double control;

  /// Small buttons and text buttons.
  final double small;

  /// Text fields and selects.
  final double field;

  /// Cards and sheets.
  final double plate;

  /// Dialogs.
  final double dialog;

  /// The largest radius of what has fully round ends, such as an icon button, a
  /// chip, a badge or a day in a calendar. Null sets no limit.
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

/// How compact the controls are. It is ui_core's [RawDensity].
///
/// {@category Theme}
typedef PolariscopeDensity = RawDensity;

/// Polariscope's theme: colours, text styles, corners, effects, and a style for
/// each kind of component.
///
/// A component's own `style` comes before the one here.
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
  /// A theme with the given values; what is null is Polariscope's own in dark
  /// mode.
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

  /// Polariscope in dark mode. With a [dye], main buttons and selections have
  /// its colour.
  factory PolariscopeThemeData.dark({
    PolariscopeEffects effects = PolariscopeEffects.standard,
    PolariscopeDye dye = PolariscopeDye.clear,
  }) => PolariscopeThemeData(
    colors: _dyed(const PolariscopeColors.dark(), dye),
    effects: effects,
    dye: dye,
  );

  /// Polariscope in light mode. With a [dye], main buttons and selections have
  /// its colour.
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

  /// A theme from a few colours of your own, as in [PolariscopeColors.from].
  ///
  /// Without a [key], main buttons and selections have the colour of the [dye].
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

  /// The colours.
  final PolariscopeColors colors;

  /// The text styles.
  final PolariscopeTextTheme textTheme;

  /// The corner radii.
  final PolariscopeShapes shapes;

  /// How strongly the colours in the plastic show.
  final PolariscopeEffects effects;

  /// The colour of the plastic; [PolariscopeDye.clear] for none.
  final PolariscopeDye dye;

  /// The icons of the components, such as the one to close.
  final RawGlyphs glyphs;

  /// Whether components continue the bands of what they are on
  /// ([PolariscopeMerge.merge]) or have bands of their own
  /// ([PolariscopeMerge.separate]), for each kind of component.
  ///
  /// The kind is the widget's type, such as `PolariscopeCard`. By default all
  /// of them continue the bands. A [PolariscopeMergeScope] comes before this,
  /// and a component whose style has bands is always separate.
  ///
  /// ```dart
  /// final theme = PolariscopeThemeData(
  ///   merges: const PolariscopeMerges(
  ///     byKind: {PolariscopeCard: PolariscopeMerge.separate},
  ///   ),
  /// );
  /// ```
  final PolariscopeMerges merges;

  /// How compact the controls are.
  ///
  /// It doesn't change sizes and padding that a style sets, nor the area that
  /// takes a press.
  final PolariscopeDensity density;

  /// How fast the plastic answers a press.
  final PolariscopeMotion motion;

  /// The style of every [PolariscopeButton].
  final PolariscopeStyle? buttonStyle;

  /// The style of every [PolariscopeButton.primary].
  final PolariscopeStyle? primaryButtonStyle;

  /// The style of every [PolariscopeButton.text].
  final PolariscopeStyle? textButtonStyle;

  /// The style of every [PolariscopeIconButton].
  final PolariscopeStyle? iconButtonStyle;

  /// The style of every [PolariscopeToolbar].
  final PolariscopeStyle? toolbarStyle;

  /// The style of every [PolariscopeFloatingActionButton].
  final PolariscopeStyle? fabStyle;

  /// The style of every [PolariscopeCard].
  final PolariscopeStyle? cardStyle;

  /// The style of every [PolariscopeLineChart], [PolariscopeBarChart] and
  /// [PolariscopeScatterChart].
  final PolariscopeStyle? chartStyle;

  /// The style of every [PolariscopeDonutChart].
  final PolariscopeStyle? donutChartStyle;

  /// The style of every [PolariscopeGauge].
  final PolariscopeStyle? gaugeStyle;

  /// The style of every [PolariscopeHeatmap].
  final PolariscopeStyle? heatmapStyle;

  /// The style of every [PolariscopeNavigationBar] and
  /// [PolariscopeNavigationRail].
  final PolariscopeStyle? navigationStyle;

  /// The style of every [PolariscopeTable].
  final PolariscopeStyle? tableStyle;

  /// The style of every [PolariscopeDataTable].
  final PolariscopeStyle? dataTableStyle;

  /// The style of every [PolariscopeSplitView].
  final PolariscopeStyle? splitViewStyle;

  /// The style of every [PolariscopePageDots].
  final PolariscopeStyle? pageDotsStyle;

  /// The style of every [PolariscopeCarousel].
  final PolariscopeStyle? carouselStyle;

  /// The style of every [PolariscopeReorderableList].
  final PolariscopeStyle? reorderableListStyle;

  /// The style of every [PolariscopeSwipeActions].
  final PolariscopeStyle? swipeActionsStyle;

  /// The style of every [PolariscopeTree].
  final PolariscopeStyle? treeViewStyle;

  /// The style of every [PolariscopeSectionHeader].
  final PolariscopeStyle? sectionHeaderStyle;

  /// The style of every [PolariscopeListGroup].
  final PolariscopeStyle? listGroupStyle;

  /// The style of every [PolariscopeDisclosure].
  final PolariscopeStyle? disclosureStyle;

  /// The style of every [PolariscopeAccordion].
  final PolariscopeStyle? accordionStyle;

  /// The style of every [PolariscopeAvatar].
  final PolariscopeStyle? avatarStyle;

  /// The style of every [PolariscopeKbd].
  final PolariscopeStyle? kbdStyle;

  /// The style of every [PolariscopeDescriptionList].
  final PolariscopeStyle? descriptionListStyle;

  /// The style of every [PolariscopeTimeline].
  final PolariscopeStyle? timelineStyle;

  /// The style of every [PolariscopeSwap].
  final PolariscopeStyle? swapStyle;

  /// The style of every [PolariscopeAnimatedRows].
  final PolariscopeStyle? animatedRowsStyle;

  /// The style of every [PolariscopeCounter].
  final PolariscopeStyle? counterStyle;

  /// The style of every [PolariscopeArrivingText].
  final PolariscopeStyle? arrivingTextStyle;

  /// The style of every [PolariscopeFollowEnd].
  final PolariscopeStyle? followEndStyle;

  /// The style of every [PolariscopeWorkMark].
  final PolariscopeStyle? workMarkStyle;

  /// The style of every [PolariscopeCodeBlock].
  final PolariscopeStyle? codeBlockStyle;

  /// The style of every [PolariscopeSoundBars].
  final PolariscopeStyle? soundBarsStyle;

  /// The style of every [PolariscopeSlideToConfirm] and
  /// [PolariscopeHoldToConfirm].
  final PolariscopeStyle? confirmStyle;

  /// The style of the list of every [PolariscopeMentions].
  final PolariscopeStyle? mentionsStyle;

  /// The style of the viewer that [showPolariscopeImageViewer] opens.
  final PolariscopeStyle? imageViewerStyle;

  /// The style of every card in a [PolariscopeBoard].
  final PolariscopeStyle? boardStyle;

  /// The style of every [PolariscopeMedia].
  final PolariscopeStyle? mediaStyle;

  /// The style of every [PolariscopeStat].
  final PolariscopeStyle? statStyle;

  /// The style of every [PolariscopeChatBubble].
  final PolariscopeStyle? chatBubbleStyle;

  /// The style of every [PolariscopeScrollArea].
  final PolariscopeStyle? scrollAreaStyle;

  /// The style of every [PolariscopeCalendar].
  final PolariscopeStyle? calendarStyle;

  /// The style of every [PolariscopeDatePicker], [PolariscopeDateRangePicker]
  /// and [PolariscopeDateTimePicker].
  final PolariscopeStyle? datePickerStyle;

  /// The style of every [PolariscopeTimeField] and [PolariscopeDateField].
  final PolariscopeStyle? timeFieldStyle;

  /// The style of every [PolariscopeDialog].
  final PolariscopeStyle? dialogStyle;

  /// The style of every [PolariscopeTextSelectionMenu].
  final PolariscopeStyle? textContextMenuStyle;

  /// The style of every [PolariscopeSearchField], [PolariscopePasswordField]
  /// and [PolariscopeCombobox].
  final PolariscopeStyle? textFieldStyle;

  /// The style of every [PolariscopeSelect].
  final PolariscopeStyle? selectStyle;

  /// The style of every [PolariscopeBadge].
  final PolariscopeStyle? badgeStyle;

  /// The style of every [PolariscopeTag].
  final PolariscopeStyle? tagStyle;

  /// The style of every [PolariscopeBanner].
  final PolariscopeStyle? bannerStyle;

  /// The style of every [PolariscopeStatusView].
  final PolariscopeStyle? statusViewStyle;

  /// The style of every [PolariscopeSpinner].
  final PolariscopeStyle? spinnerStyle;

  /// The style of every [PolariscopeSkeleton].
  final PolariscopeStyle? skeletonStyle;

  /// The style of every [PolariscopeMeter].
  final PolariscopeStyle? meterStyle;

  /// The style of every [PolariscopeRefreshIndicator].
  final PolariscopeStyle? refreshStyle;

  /// The style of every [PolariscopeMenuSurface], [PolariscopeMenu] and
  /// [PolariscopeContextMenu].
  final PolariscopeStyle? menuStyle;

  /// The style of every [PolariscopeNumberField].
  final PolariscopeStyle? numberFieldStyle;

  /// The style of every [PolariscopeOtpField].
  final PolariscopeStyle? otpFieldStyle;

  /// The style of every [PolariscopeTagInput].
  final PolariscopeStyle? tagInputStyle;

  /// The style of every [PolariscopeFileUpload].
  final PolariscopeStyle? fileUploadStyle;

  /// The style of every [PolariscopeLink].
  final PolariscopeStyle? linkStyle;

  /// The style of every [PolariscopeListTile].
  final PolariscopeStyle? listRowStyle;

  /// The style of every [PolariscopeDivider].
  final PolariscopeStyle? dividerStyle;

  /// The style of every [PolariscopeProgressBar].
  final PolariscopeStyle? progressStyle;

  /// The style of every [PolariscopeMenuBar].
  final PolariscopeStyle? menuBarStyle;

  /// The style of every [PolariscopeAppBar].
  final PolariscopeStyle? appBarStyle;

  /// The style of every [PolariscopeScaffold].
  final PolariscopeStyle? scaffoldStyle;

  /// The style of every [PolariscopeBreadcrumb].
  final PolariscopeStyle? breadcrumbStyle;

  /// The style of every [PolariscopePagination].
  final PolariscopeStyle? paginationStyle;

  /// The style of every [PolariscopeStepProgress].
  final PolariscopeStyle? stepProgressStyle;

  /// The style of every [PolariscopeCommandPalette].
  final PolariscopeStyle? commandPaletteStyle;

  /// The style of every [PolariscopeTooltip].
  final PolariscopeStyle? tooltipStyle;

  /// The style of every [PolariscopePopover] and [PolariscopeHoverCard].
  final PolariscopeStyle? popoverStyle;

  /// The style of every [PolariscopeSheet] and [PolariscopeSideSheet].
  final PolariscopeStyle? sheetStyle;

  /// The style of every [PolariscopeActionSheet].
  final PolariscopeStyle? actionSheetStyle;

  /// The style of every [PolariscopeTour].
  final PolariscopeStyle? tourStyle;

  /// The style of every [PolariscopeRulerPicker].
  final PolariscopeStyle? rulerPickerStyle;

  /// The style of every [PolariscopeDialPicker].
  final PolariscopeStyle? dialPickerStyle;

  /// The style of every [PolariscopeColorPicker].
  final PolariscopeStyle? colorPickerStyle;

  /// The style of every [PolariscopeWheelPicker].
  final PolariscopeStyle? wheelPickerStyle;

  /// The style of every [PolariscopeToaster].
  final PolariscopeStyle? toastStyle;

  /// The style of every [PolariscopeCheckbox].
  final PolariscopeStyle? checkboxStyle;

  /// The style of every [PolariscopeRadio].
  final PolariscopeStyle? radioStyle;

  /// The style of every [PolariscopeSwitch].
  final PolariscopeStyle? switchStyle;

  /// The style of every [PolariscopeSlider].
  final PolariscopeStyle? sliderStyle;

  /// The style of every [PolariscopeRangeSlider].
  final PolariscopeStyle? rangeSliderStyle;

  /// The style of every [PolariscopeChip].
  final PolariscopeStyle? chipStyle;

  /// The style of every [PolariscopeSegmentedButton].
  final PolariscopeStyle? segmentedStyle;

  /// The style of every [PolariscopeTabBar].
  final PolariscopeStyle? tabsStyle;

  /// The style of every [PolariscopeRating].
  final PolariscopeStyle? ratingStyle;

  /// The style of every [PolariscopeToggleGroup].
  final PolariscopeStyle? toggleGroupStyle;

  /// The style of every [PolariscopeButtonGroup].
  final PolariscopeStyle? buttonGroupStyle;

  /// The style of every [PolariscopeSplitButton].
  final PolariscopeStyle? splitButtonStyle;

  /// The style of every [PolariscopeCheckboxGroup].
  final PolariscopeStyle? checkboxGroupStyle;

  /// The style of every [PolariscopeRadioGroup].
  final PolariscopeStyle? radioGroupStyle;

  /// Light or dark.
  Brightness get brightness => colors.brightness;

  /// A copy with the values you give.
  ///
  /// A new [dye] also changes the colour of main buttons, unless you give
  /// [colors] too. New [colors] also change the colours of the text styles,
  /// unless you give a [textTheme] too.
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

/// Shows [child] with [data], the theme a component makes from the one round
/// it. Not exported.
Widget polariscopePartTheme({
  required PolariscopeThemeData data,
  required Widget child,
}) => PolariscopeTheme._ofPart(data: data, child: child);

/// The context that a route opened from [context] takes its theme from: outside
/// the component that [context] is in. Not exported.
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

/// Gives [data] to the widgets below it.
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

  /// Polariscope's smallest areas that take a press: 32 by 32 for a finger and
  /// 24 by 24 for a pointer.
  ///
  /// A component that is drawn smaller takes a press around it too. For larger
  /// areas put a `RawTapTargetScope` around the app:
  ///
  /// ```dart
  /// RawTapTargetScope(targets: RawTapTargets.material, child: PolariscopeApp(home: home))
  /// ```
  static const RawTapTargets tapTargets = RawTapTargets(touch: Size.square(32));

  static final PolariscopeThemeData _fallback = PolariscopeThemeData();

  /// The theme above [context]; Polariscope's own in dark mode when there is
  /// none.
  static PolariscopeThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PolariscopeTheme>()?.data ??
      _fallback;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      PolariscopeTheme(data: data, child: child);

  @override
  bool updateShouldNotify(PolariscopeTheme oldWidget) => data != oldWidget.data;
}
