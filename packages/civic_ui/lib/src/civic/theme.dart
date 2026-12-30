/// The theme: colours, text styles, spacing, motion and the styles of the
/// components.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'dart:ui' show lerpDouble;

import 'fonts.dart';
import 'knobs.dart';
import 'parts/paint.dart' show CivicMetrics;

export 'knobs.dart' hide civicSpringOf;

/// How a component looks, like Material's `ButtonStyle`. Every property can
/// depend on the component's states. A component takes each property from its
/// own `style` first, then from its style in [CivicThemeData], then from
/// Civic's defaults.
///
/// A component uses `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
/// `shape`, `borderRadius`, `padding`, `corners`, `minimumSize`, `maximumSize`,
/// `fixedSize`, `textStyle`, `iconSize` and `shadows`. Where it is different,
/// its `style` says so. Of `shape`, `borderRadius` and `corners` the first that
/// is set counts.
///
/// ```dart
/// CivicButton(
///   style: CivicStyle(
///     padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 32)),
///   ),
///   onPressed: () {},
///   child: const Text('Continue'),
/// )
/// ```
typedef CivicStyle = RawStyle;

/// What a tag, a status or a message is about.
enum CivicTone {
  /// Nothing special, such as "Draft" or "Closed".
  neutral,

  /// Something is happening, such as "In progress".
  info,

  /// Something went well, such as "Approved".
  success,

  /// Something needs attention, such as "Due soon".
  warning,

  /// Something went wrong, such as "Rejected".
  error,
}

/// The spaces inside and between components.
abstract final class CivicSpacing {
  /// 2, inside small things.
  static const double s2 = 2;

  /// 4, inside a tag.
  static const double s4 = 4;

  /// 8, between a label, its help text and the field.
  static const double s8 = 8;

  /// 12, between the options of a list.
  static const double s12 = 12;

  /// 16, between paragraphs.
  static const double s16 = 16;

  /// 20, the page margin on a phone.
  static const double s20 = 20;

  /// 24, between the fields of a form.
  static const double s24 = 24;

  /// 32, before a button, and the page margin on a tablet.
  static const double s32 = 32;

  /// 40, the page margin on a computer.
  static const double s40 = 40;

  /// 48, between the sections of a page.
  static const double s48 = 48;

  /// 64, at the end of a page.
  static const double s64 = 64;
}

/// The window widths, page margins and column widths.
abstract final class CivicLayout {
  /// The window width from which a page is no longer a phone's.
  static const double medium = 600;

  /// The window width from which a page is a computer's.
  static const double expanded = 1024;

  /// Whether a window of [width] shows the pages as an app does: the main pages
  /// at the bottom and a top bar with a back button. That is below [expanded];
  /// from there it is a website with a header and the navigation at the side.
  static bool isApp(double width) => width < expanded;

  /// The greatest width of text and fields, about 70 characters.
  static const double readingWidth = 640;

  /// The greatest width of a page's content.
  static const double maxContentWidth = 1200;

  /// The width of the navigation at the side, from [expanded].
  static const double sideNavigationWidth = 240;

  /// The space before the items of the navigation at the side.
  static const double sideNavigationInset = CivicSpacing.s20;

  /// The width of a page without navigation at the side, centred in a wider
  /// window. For another width, set [CivicScaffold.pageWidth].
  static const double pageWidth = 960;

  /// How much a page's heading grows at most with the user's text size.
  static const double headingScaleMost = 1.5;

  /// The space at the sides of a page of [frame] in a window of [width], at
  /// least the page margin.
  static double frameInset(double width, {double frame = pageWidth}) {
    final margin = marginFor(width);
    final centred = (width - frame) / 2;
    return centred > margin ? centred : margin;
  }

  /// The space before the navigation at the side in a window of [width].
  static double navigationOffset(double width, {double frame = pageWidth}) =>
      frameInset(width, frame: frame) - sideNavigationInset;

  /// The page margin for a window of [width]: 20, from [medium] 32, from
  /// [expanded] 40.
  static double marginFor(double width) => width >= expanded
      ? CivicSpacing.s40
      : width >= medium
      ? CivicSpacing.s32
      : CivicSpacing.s20;
}

/// The text styles. A theme has two sets, one for phones and one for wider
/// windows; [CivicTheme.textOf] gives the right one.
@immutable
final class CivicTextTheme with Diagnosticable {
  /// Text styles from single ones.
  const CivicTextTheme({
    required this.headingXL,
    required this.headingL,
    required this.headingM,
    required this.headingS,
    required this.body,
    required this.bodySmall,
    required this.label,
    required this.caption,
    required this.button,
    required this.code,
    this.capHeight = atkinsonCapHeight,
  });

  /// Civic's text styles in [color], and in [secondary] for less important
  /// text. [wide] is for windows from [CivicLayout.medium].
  ///
  /// [typeface] is the font; give its `capHeight`, or read it with
  /// `RawTypeface.fromAsset`, so that text is in the middle of a button. [code]
  /// always has its own font. [fontFamilyFallback] names fonts for characters
  /// that the others lack.
  factory CivicTextTheme.standard({
    required Color color,
    required Color secondary,
    bool wide = false,
    RawTypeface typeface = atkinson,
    List<String> fontFamilyFallback = const [],
  }) {
    // Each face by the name Flutter registers it by (a package's own under
    // its prefix), so the app's fallback families keep their own names.
    final family = typeface.fontFamily;
    final capHeight = typeface.capHeight ?? atkinsonCapHeight;
    final fallback = [
      ...typeface.fallback,
      civicFontFamily('NotoSansArabic'),
      ...fontFamilyFallback,
    ];
    TextStyle face(double size, double height, FontWeight weight, Color c) =>
        TextStyle(
          inherit: false,
          fontFamily: family,
          fontFamilyFallback: rawWithKeySigns(fallback),
          fontSize: size,
          height: height,
          fontWeight: weight,
          color: c,
          leadingDistribution: TextLeadingDistribution.even,
          textBaseline: TextBaseline.alphabetic,
          decoration: TextDecoration.none,
        );
    const bold = FontWeight.w700;
    const regular = FontWeight.w400;
    return CivicTextTheme(
      headingXL: face(wide ? 44 : 32, wide ? 1.12 : 1.16, bold, color),
      headingL: face(wide ? 34 : 27, 1.18, bold, color),
      headingM: face(wide ? 24 : 21, 1.25, bold, color),
      headingS: face(wide ? 19 : 18, 1.32, bold, color),
      body: face(wide ? 19 : 18, 1.45, regular, color),
      bodySmall: face(16, 1.4, regular, secondary),
      label: face(wide ? 19 : 18, 1.32, bold, color),
      caption: face(wide ? 19 : 17, 1.3, regular, secondary),
      button: face(wide ? 19 : 18, 1.2, bold, color),
      capHeight: capHeight,
      code: TextStyle(
        inherit: false,
        fontFamily: civicFontFamily('AtkinsonMono'),
        fontFamilyFallback: rawWithKeySigns(
          fontFamilyFallback.isEmpty ? null : fontFamilyFallback,
        ),
        fontSize: wide ? 22 : 20,
        height: 1.3,
        fontWeight: bold,
        color: color,
        letterSpacing: 1,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        decoration: TextDecoration.none,
      ),
    );
  }

  /// The title of a page, or its question.
  final TextStyle headingXL;

  /// A smaller title of a page.
  final TextStyle headingL;

  /// The heading of a section.
  final TextStyle headingM;

  /// The heading of a group, or the title of a row.
  final TextStyle headingS;

  /// Normal text.
  final TextStyle body;

  /// Smaller, less important text, such as the second line of a row.
  final TextStyle bodySmall;

  /// A bold label, such as in a summary. The label of a field uses [body].
  final TextStyle label;

  /// A help text, or a text above a heading.
  final TextStyle caption;

  /// The label of a button.
  final TextStyle button;

  /// A code or a reference number.
  final TextStyle code;

  /// The height of the font's capital letters, as a fraction of its size. It
  /// centres text in a button.
  final double capHeight;

  /// The [capHeight] of [atkinson].
  static const double atkinsonCapHeight = 0.668;

  /// Atkinson Hyperlegible Next, the default font.
  static const RawTypeface atkinson = RawTypeface(
    family: 'AtkinsonNext',
    package: civicFontPackage,
    capHeight: atkinsonCapHeight,
  );

  /// Fraunces, a font with serifs for headings, in the weights 600 and 700; see
  /// [withHeadings].
  static const RawTypeface fraunces = RawTypeface(
    family: 'Fraunces',
    package: civicFontPackage,
    capHeight: 0.7,
  );

  /// A copy with the given styles replaced.
  CivicTextTheme copyWith({
    TextStyle? headingXL,
    TextStyle? headingL,
    TextStyle? headingM,
    TextStyle? headingS,
    TextStyle? body,
    TextStyle? bodySmall,
    TextStyle? label,
    TextStyle? caption,
    TextStyle? button,
    TextStyle? code,
    double? capHeight,
  }) => CivicTextTheme(
    headingXL: headingXL ?? this.headingXL,
    headingL: headingL ?? this.headingL,
    headingM: headingM ?? this.headingM,
    headingS: headingS ?? this.headingS,
    body: body ?? this.body,
    bodySmall: bodySmall ?? this.bodySmall,
    label: label ?? this.label,
    caption: caption ?? this.caption,
    button: button ?? this.button,
    code: code ?? this.code,
    capHeight: capHeight ?? this.capHeight,
  );

  /// A copy with every size multiplied by [fontSizeFactor], and with
  /// [letterSpacing] when given.
  ///
  /// ```dart
  /// final big = CivicTextTheme.standard(color: text, secondary: grey).apply(fontSizeFactor: 1.2);
  /// ```
  CivicTextTheme apply({double fontSizeFactor = 1, double? letterSpacing}) {
    TextStyle s(TextStyle x) => x.copyWith(
      fontSize: (x.fontSize ?? 18) * fontSizeFactor,
      letterSpacing: letterSpacing,
    );
    return CivicTextTheme(
      headingXL: s(headingXL),
      headingL: s(headingL),
      headingM: s(headingM),
      headingS: s(headingS),
      body: s(body),
      bodySmall: s(bodySmall),
      label: s(label),
      caption: s(caption),
      button: s(button),
      code: s(code),
      capHeight: capHeight,
    );
  }

  /// A copy with the four headings in another font. What you leave out stays as
  /// it is.
  ///
  /// ```dart
  /// final serif = text.withHeadings(CivicTextTheme.fraunces, weight: FontWeight.w600);
  /// ```
  CivicTextTheme withHeadings(
    RawTypeface typeface, {
    FontWeight? weight,
    double? letterSpacing,
    double? height,
  }) {
    TextStyle s(TextStyle x) => x.copyWith(
      fontFamily: typeface.fontFamily,
      fontFamilyFallback: [...typeface.fallback, ...?x.fontFamilyFallback],
      fontWeight: weight,
      letterSpacing: letterSpacing,
      height: height,
    );
    return copyWith(
      headingXL: s(headingXL),
      headingL: s(headingL),
      headingM: s(headingM),
      headingS: s(headingS),
    );
  }

  /// Between [a] and [b].
  static CivicTextTheme lerp(CivicTextTheme a, CivicTextTheme b, double t) {
    if (identical(a, b)) return a;
    TextStyle s(TextStyle x, TextStyle y) => TextStyle.lerp(x, y, t)!;
    return CivicTextTheme(
      headingXL: s(a.headingXL, b.headingXL),
      headingL: s(a.headingL, b.headingL),
      headingM: s(a.headingM, b.headingM),
      headingS: s(a.headingS, b.headingS),
      body: s(a.body, b.body),
      bodySmall: s(a.bodySmall, b.bodySmall),
      label: s(a.label, b.label),
      caption: s(a.caption, b.caption),
      button: s(a.button, b.button),
      code: s(a.code, b.code),
      capHeight: a.capHeight + (b.capHeight - a.capHeight) * t,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicTextTheme &&
      other.headingXL == headingXL &&
      other.headingL == headingL &&
      other.headingM == headingM &&
      other.headingS == headingS &&
      other.body == body &&
      other.bodySmall == bodySmall &&
      other.label == label &&
      other.caption == caption &&
      other.button == button &&
      other.code == code &&
      other.capHeight == capHeight;

  @override
  int get hashCode => Object.hash(
    headingXL,
    headingL,
    headingM,
    headingS,
    body,
    bodySmall,
    label,
    caption,
    button,
    code,
    capHeight,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, style) in [
      ('headingXL', headingXL),
      ('headingL', headingL),
      ('headingM', headingM),
      ('headingS', headingS),
      ('body', body),
      ('bodySmall', bodySmall),
      ('label', label),
      ('caption', caption),
      ('button', button),
      ('code', code),
    ]) {
      properties.add(DiagnosticsProperty<TextStyle>(name, style));
    }
    properties.add(DoubleProperty('capHeight', capHeight));
  }
}

/// The theme: colours, text styles, spacing, motion and the styles of the
/// components. Start from [CivicThemeData.light], [CivicThemeData.dark] or your
/// own colours with [CivicThemeData.from], and change it with [copyWith].
///
/// ```dart
/// final theme = CivicThemeData.light();
/// final mine = CivicThemeData.from(
///   brightness: Brightness.light,
///   action: const Color(0xFF00594C),
/// );
/// ```
@immutable
final class CivicThemeData with Diagnosticable {
  /// A theme from every single value. Most apps use [CivicThemeData.light],
  /// [CivicThemeData.dark] or [CivicThemeData.from].
  CivicThemeData({
    required this.brightness,
    required this.scaffoldBackground,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textDisabled,
    required this.action,
    required this.onAction,
    required this.actionEdge,
    required this.secondaryFill,
    required this.onSecondary,
    required this.secondaryEdge,
    Color? floatingEdge,
    Color? destructiveEdge,
    Color? onDestructiveFill,
    Color? destructiveFill,
    Color? buttonEdge,
    Color? onButtonFill,
    Color? buttonFill,
    required this.danger,
    required this.onDanger,
    required this.dangerEdge,
    required this.success,
    required this.onSuccess,
    required this.border,
    required this.rule,
    required this.focus,
    required this.onFocus,
    required this.disabledFill,
    required this.tones,
    required this.text,
    required this.compactText,
    this.tapTargets = RawTapTargets.fallback,
    this.edge = const CivicEdge(),
    this.underline = const CivicUnderline(),
    this.fieldSide,
    this.noticeRule = 4,
    double? controlHeight,
    this.density = RawDensity.standard,
    this.tabForm = CivicTabForm.underlined,
    this.tagForm = CivicTagForm.tinted,
    this.measure = CivicLayout.readingWidth,
    this.spacing = RawSpacing.fallback,
    this.motion = CivicMotion.standard,
    this.glyphs = CivicGlyphs.roles,
    this.extensions = RawThemeExtensions.empty,
    this.typeface = CivicTextTheme.atkinson,
    RawShapeScheme? shapeScheme,
    this.primaryButtonStyle,
    this.secondaryButtonStyle,
    this.startButtonStyle,
    this.destructiveButtonStyle,
    this.iconButtonStyle,
    this.linkStyle,
    this.textFieldStyle,
    this.searchButtonStyle,
    this.selectStyle,
    this.checkboxStyle,
    this.radioStyle,
    this.switchStyle,
    this.tabStyle,
    this.navigationStyle,
    this.topBarStyle,
    this.paginationStyle,
    this.listRowStyle,
    this.tagStyle,
    this.detailsStyle,
    this.tableStyle,
    this.summaryListStyle,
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
    this.boardStyle,
    this.imageViewerStyle,
    this.insetStyle,
    this.panelStyle,
    this.bannerStyle,
    this.errorSummaryStyle,
    this.dialogStyle,
    this.toastStyle,
    this.toggleStyle,
    this.chipStyle,
    this.sliderStyle,
    this.ratingStyle,
    this.calendarStyle,
    this.wheelPickerStyle,
    this.colorPickerStyle,
    this.kbdStyle,
    this.menuStyle,
    this.popoverStyle,
    this.tooltipStyle,
    this.sheetStyle,
    this.commandPaletteStyle,
    this.cardStyle,
    this.accordionStyle,
    this.stepIndicatorStyle,
    this.pageDotsStyle,
    this.carouselStyle,
    this.scrollAreaStyle,
    this.splitViewStyle,
    this.reorderableListStyle,
    this.swipeActionsStyle,
    this.treeStyle,
    this.avatarStyle,
    this.badgeStyle,
    this.imageStyle,
    this.keyFigureStyle,
    this.spinnerStyle,
    this.progressBarStyle,
    this.skeletonStyle,
    this.meterStyle,
    this.chartStyle,
    this.pieChartStyle,
    this.pullToRefreshStyle,
    this.actionBarStyle,
    this.sectionHeaderStyle,
    this.pageHeadingStyle,
    this.amountStyle,
    this.emptyStateStyle,
    this.listGroupStyle,
    this.breadcrumbsStyle,
    this.backLinkStyle,
    this.fileUploadStyle,
    this.fieldsetStyle,
    this.dividerStyle,
  }) : shapeScheme = shapeScheme ?? defaultShapeScheme,
       buttonFill = buttonFill ?? action,
       onButtonFill = onButtonFill ?? onAction,
       buttonEdge = buttonEdge ?? actionEdge,
       destructiveFill = destructiveFill ?? danger,
       onDestructiveFill = onDestructiveFill ?? onDanger,
       destructiveEdge = destructiveEdge ?? dangerEdge,
       floatingEdge = floatingEdge ?? rule,
       _ownControlHeight = controlHeight;

  /// Civic in light mode.
  factory CivicThemeData.light() =>
      CivicThemeData.from(brightness: Brightness.light);

  /// Civic in dark mode.
  factory CivicThemeData.dark() =>
      CivicThemeData.from(brightness: Brightness.dark);

  /// Civic in the colours of [palette].
  ///
  /// Its colours are, in this order: [action], [scaffoldBackground],
  /// [background] and [textPrimary]. Only the first is needed; the others are
  /// Civic's when left out.
  ///
  /// ```dart
  /// const harbour = RawNamedPalette(
  ///   id: 'harbour',
  ///   label: 'Harbour',
  ///   swatches: [Color(0xFF00596B)],
  ///   darkSwatches: [Color(0xFF66C8DA)],
  /// );
  /// final day = CivicThemeData.fromPalette(harbour, Brightness.light);
  /// ```
  factory CivicThemeData.fromPalette(
    RawNamedPalette palette,
    Brightness brightness,
  ) {
    if (palette == defaultPalette) {
      return CivicThemeData.from(brightness: brightness);
    }
    final swatches = palette.swatchesFor(brightness);
    final made = CivicThemeData.from(
      brightness: brightness,
      action: swatches.first,
    );
    if (swatches.length == 1) return made;
    if (swatches.length == 2) {
      return made.copyWith(scaffoldBackground: swatches[1]);
    }
    // What lies between the page and its words is Civic's own share of the
    // way from one to the other, so an open list on a brown page is brown.
    final page = swatches[2];
    final ink = swatches.length > 3 ? swatches[3] : made.textPrimary;
    final dark = made.isDark;
    Color toward(Color colour, double share) =>
        Color.alphaBlend(colour.withValues(alpha: share), page);
    final rule = toward(ink, dark ? 0.21 : 0.3);
    return made.copyWith(
      scaffoldBackground: swatches[1],
      background: page,
      surface: toward(ink, dark ? 0.05 : 0.055),
      textPrimary: ink,
      textSecondary: toward(ink, 0.76),
      textDisabled: toward(ink, dark ? 0.48 : 0.6),
      secondaryFill: toward(made.action, dark ? 0.2 : 0.13),
      secondaryEdge: toward(made.action, dark ? 0.45 : 0.4),
      border: dark ? toward(ink, 0.83) : ink,
      rule: rule,
      floatingEdge: dark ? toward(ink, 0.39) : rule,
      disabledFill: toward(ink, dark ? 0.07 : 0.11),
      tones: {
        ...made.tones,
        CivicTone.neutral: (toward(ink, dark ? 0.1 : 0.09), ink),
      },
    );
  }

  /// Civic's own colours, the default of [CivicApp] and [CivicHost].
  static const RawNamedPalette defaultPalette = RawNamedPalette(
    id: 'civic',
    label: 'Civic',
    swatches: [Color(0xFF0F4C81)],
    darkSwatches: [Color(0xFF7DB8F2)],
  );

  /// Civic in your own colours and font. What you leave out stays Civic's.
  ///
  /// Your colours are used exactly as given, so choose ones that can be read on
  /// the page. The text on a button is white or dark, whichever is easier to
  /// read. For [typeface] and [fontFamilyFallback], see
  /// [CivicTextTheme.standard]. For more than one palette, use
  /// [CivicThemeData.fromPalette].
  factory CivicThemeData.from({
    required Brightness brightness,
    Color? action,
    Color? danger,
    Color? success,
    Color? focus,
    RawTypeface typeface = CivicTextTheme.atkinson,
    List<String> fontFamilyFallback = const [],
    RawShapeScheme? shapeScheme,
  }) {
    final dark = brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF1F3F5) : const Color(0xFF0C1116);
    final secondary = dark ? const Color(0xFFB8C0C7) : const Color(0xFF474F57);
    final page = dark ? const Color(0xFF151B20) : const Color(0xFFFFFFFF);
    // The ground pages stand on: a cool blue-grey in light mode, the deepest
    // slate in dark mode; cards, fields and lists stand on it in the page's
    // colour.
    final scaffoldBackground = dark
        ? const Color(0xFF0B0F12)
        : const Color(0xFFECF0F4);
    // Civic's own tones: deep in light mode and light in dark mode, plain to
    // read on the page and its ground.
    final act =
        action ?? (dark ? const Color(0xFF7DB8F2) : const Color(0xFF0F4C81));
    final onAct = _onColor(act);
    final err =
        danger ?? (dark ? const Color(0xFFFF9A8F) : const Color(0xFFA11207));
    final ok =
        success ?? (dark ? const Color(0xFF7FD6A2) : const Color(0xFF045D33));
    const onPlate = Color(0xFF0C1116);
    final plate = focus ?? const Color(0xFFFFD21F);
    // A solid button's face: in light mode the action itself; in dark mode
    // Civic's own light blue (and red) for words deepen on a face to carry
    // white words, an app's colour stands as given.
    final (buttonFill, onButtonFill, buttonEdge) = !dark
        ? (act, onAct, _edgeOf(act, dark))
        : action == null
        ? (
            const Color(0xFF006FCE),
            const Color(0xFFFFFFFF),
            const Color(0xFF004B8C),
          )
        : (act, onAct, _edgeOf(act, dark));
    final (destructiveFill, onDestructiveFill, destructiveEdge) = !dark
        ? (err, _onColor(err), _edgeOf(err, dark))
        : danger == null
        ? (
            const Color(0xFFDC1905),
            const Color(0xFFFFFFFF),
            const Color(0xFF961103),
          )
        : (err, _onColor(err), _edgeOf(err, dark));
    // A secondary button's face: the action's own tint, no stroke round it.
    final tint = Color.alphaBlend(
      act.withValues(alpha: dark ? 0.2 : 0.13),
      page,
    );
    return CivicThemeData(
      brightness: brightness,
      scaffoldBackground: scaffoldBackground,
      background: page,
      surface: dark ? const Color(0xFF1E262C) : const Color(0xFFF0F2F4),
      textPrimary: ink,
      textSecondary: secondary,
      textDisabled: dark ? const Color(0xFF7D868E) : const Color(0xFF6B7178),
      action: act,
      onAction: onAct,
      actionEdge: _edgeOf(act, dark),
      // The secondary button: a face of the action's tint with its words in
      // the action colour, on a deeper tint's edge: a button by its shape,
      // its seat and its edge, as the primary is, quieter than it, and never
      // a box drawn round words (no stroke) nor a link (it has a face).
      secondaryFill: tint,
      onSecondary: act,
      secondaryEdge: Color.alphaBlend(
        act.withValues(alpha: dark ? 0.45 : 0.4),
        page,
      ),
      danger: err,
      onDanger: _onColor(err),
      dangerEdge: _edgeOf(err, dark),
      success: ok,
      onSuccess: _onColor(ok),
      buttonFill: buttonFill,
      onButtonFill: onButtonFill,
      buttonEdge: buttonEdge,
      destructiveFill: destructiveFill,
      onDestructiveFill: onDestructiveFill,
      destructiveEdge: destructiveEdge,
      border: dark ? const Color(0xFFC9D0D6) : const Color(0xFF0C1116),
      rule: dark ? const Color(0xFF3F484F) : const Color(0xFFB4B8BC),
      // In dark mode a floating surface's hairline is lighter than the rows'
      // rule, so it carries the surface on the dark ground.
      floatingEdge: dark ? const Color(0xFF667077) : const Color(0xFFB4B8BC),
      focus: plate,
      onFocus: onPlate,
      disabledFill: dark ? const Color(0xFF222A30) : const Color(0xFFE3E5E7),
      tones: dark ? _darkTones : _lightTones,
      text: CivicTextTheme.standard(
        color: ink,
        secondary: secondary,
        wide: true,
        typeface: typeface,
        fontFamilyFallback: fontFamilyFallback,
      ),
      compactText: CivicTextTheme.standard(
        color: ink,
        secondary: secondary,
        typeface: typeface,
        fontFamilyFallback: fontFamilyFallback,
      ),
      shapeScheme: shapeScheme,
      typeface: typeface,
    );
  }

  static const Map<CivicTone, (Color, Color)> _lightTones = {
    CivicTone.neutral: (Color(0xFFE8EAEC), Color(0xFF2E3338)),
    CivicTone.info: (Color(0xFFDCE9F6), Color(0xFF0B3B66)),
    CivicTone.success: (Color(0xFFD9EFE2), Color(0xFF0A4D2A)),
    CivicTone.warning: (Color(0xFFFFF1B8), Color(0xFF5C4300)),
    CivicTone.error: (Color(0xFFF7DCD8), Color(0xFF7A1209)),
  };

  static const Map<CivicTone, (Color, Color)> _darkTones = {
    CivicTone.neutral: (Color(0xFF2A3238), Color(0xFFE1E5E8)),
    CivicTone.info: (Color(0xFF15324E), Color(0xFFADD4FF)),
    CivicTone.success: (Color(0xFF123A26), Color(0xFFB4EBC9)),
    CivicTone.warning: (Color(0xFF3D3104), Color(0xFFFFE58A)),
    CivicTone.error: (Color(0xFF4A1612), Color(0xFFFFC7C0)),
  };

  /// The colour of a text on [c]: white or dark, whichever is easier to read.
  static Color _onColor(Color c) => RawPalette.mostReadable(
    const [Color(0xFFFFFFFF), Color(0xFF0A1A2B)],
    on: [c],
  );

  /// The edge of a button in [c].
  static Color _edgeOf(Color c, bool dark) {
    final hsl = HSLColor.fromColor(c);
    // In dark mode a light face stands on a deep, quieter edge: darker than the
    // face and less saturated, never a brighter line under it, yet apart
    // from the dark page, so the base still reads.
    return hsl
        .withLightness((hsl.lightness * (dark ? 0.55 : 0.68)).clamp(0, 1))
        .withSaturation((hsl.saturation * (dark ? 0.7 : 1)).clamp(0, 1))
        .toColor();
  }

  /// Light or dark mode.
  final Brightness brightness;

  /// The page colour, behind the cards.
  final Color scaffoldBackground;

  /// The line between the rows of a card.
  Color get hairline => Color.lerp(rule, background, 0.5)!;

  /// The background of cards, fields, lists and dialogs.
  final Color background;

  /// A slightly different background, such as that of a pressed row.
  final Color surface;

  /// The main text colour.
  final Color textPrimary;

  /// The colour of help texts and other less important text.
  final Color textSecondary;

  /// The text of something disabled.
  final Color textDisabled;

  /// The colour of links and selected controls. Buttons use [buttonFill].
  final Color action;

  /// A text on [action].
  final Color onAction;

  /// The solid edge at the bottom of something in [action].
  final Color actionEdge;

  /// The background of a secondary button.
  final Color secondaryFill;

  /// The text of a secondary button.
  final Color onSecondary;

  /// The solid edge at the bottom of a secondary button.
  final Color secondaryEdge;

  /// The background of a button. [action], except in Civic's own dark theme,
  /// where it is darker.
  final Color buttonFill;

  /// The text of a button.
  final Color onButtonFill;

  /// The solid edge at the bottom of a button.
  final Color buttonEdge;

  /// The background of a button that deletes something. [danger], except in
  /// Civic's own dark theme, where it is darker.
  final Color destructiveFill;

  /// The text of a button that deletes something.
  final Color onDestructiveFill;

  /// The solid edge at the bottom of a button that deletes something.
  final Color destructiveEdge;

  /// The border of menus, dialogs, sheets and open lists. [rule], except in
  /// dark mode, where it is lighter.
  final Color floatingEdge;

  /// The colour of errors.
  final Color danger;

  /// A text on [danger].
  final Color onDanger;

  /// The solid edge at the bottom of something in [danger].
  final Color dangerEdge;

  /// The colour for something that went well.
  final Color success;

  /// A text on [success].
  final Color onSuccess;

  /// The border of fields and checkboxes.
  final Color border;

  /// The line between rows and sections.
  final Color rule;

  /// The background of something that has the focus.
  final Color focus;

  /// A text on [focus].
  final Color onFocus;

  /// The bar below something that has the focus.
  Color get focusBar => onFocus;

  /// The background of something disabled.
  final Color disabledFill;

  /// The background and the text colour of each tone.
  final Map<CivicTone, (Color, Color)> tones;

  /// The text styles from a window width of [CivicLayout.medium].
  final CivicTextTheme text;

  /// The text styles on a phone.
  final CivicTextTheme compactText;

  /// The heading of a page in a phone's size. For one that follows the window,
  /// use `context.civicText.headingXL`.
  TextStyle get h1 => compactText.headingXL;

  /// Normal text in a phone's size. For one that follows the window, use
  /// `context.civicText.body`.
  TextStyle get body => compactText.body;

  /// The least size of the area that takes a tap: 40 for a finger and 24 for a
  /// mouse by default.
  final RawTapTargets tapTargets;

  /// The solid edge at the bottom of buttons; [CivicEdge.flat] for none.
  final CivicEdge edge;

  /// How links are underlined.
  final CivicUnderline underline;

  /// The border of fields; 2 wide in [border] when null.
  final BorderSide? fieldSide;

  /// The width of the coloured line beside help texts, warnings and errors.
  final double noticeRule;

  /// How compact the controls are. A step changes heights by 4 and the space at
  /// the sides by 2. [tapTargets] stays as it is.
  final RawDensity density;

  /// How the tabs of a [CivicTabBar] look.
  final CivicTabForm tabForm;

  /// How a [CivicTag] shows its tone.
  final CivicTagForm tagForm;

  /// The height of buttons, fields and rows: what you gave, else 48 changed by
  /// [density].
  double get controlHeight =>
      _ownControlHeight ?? density.height(CivicMetrics.controlHeight);

  final double? _ownControlHeight;

  /// The size of a checkbox and a radio button: 24 changed by [density], at
  /// least 16.
  ///
  /// For larger ones, set [checkboxStyle] and [radioStyle], or a component's
  /// own `style`:
  ///
  /// ```dart
  /// final big = CivicStyle.from(fixedSize: const Size.square(40));
  /// CivicThemeData.light().copyWith(checkboxStyle: big, radioStyle: big)
  /// ```
  double get choiceBox => density.height(CivicMetrics.box, least: 16);

  /// The greatest width of text and fields.
  final double measure;

  /// The spaces inside and between components.
  final RawSpacing spacing;

  /// How the components move; [CivicMotion.none] turns animations off.
  final CivicMotion motion;

  /// The icons of the components, such as the one to close. [copyWith] replaces
  /// only the ones you give.
  final RawGlyphs glyphs;

  /// Your own values in the theme, found by their type:
  /// `theme.extensions.get<BrandTokens>()`.
  final RawThemeExtensions extensions;

  /// The font of the text styles. It is needed to centre text in a button.
  final RawTypeface typeface;

  /// The corners. Extra small is for bars and badges, small for buttons, tags,
  /// menus and lists, medium for cards, dialogs and sheets. Large and extra
  /// large are free for you.
  ///
  /// Fields and checkboxes have square corners with the default of 4 for small,
  /// and rounder ones above it. Rows and messages are always square.
  ///
  /// ```dart
  /// CivicThemeData.light().copyWith(shapeScheme: CivicThemeData.defaultShapeScheme.copyWith(corners: CivicThemeData.defaultShapeScheme.corners.copyWith(medium: 4)))
  /// ```
  final RawShapeScheme shapeScheme;

  /// The default corners: 2, 4, 8, 12 and 16.
  static const RawShapeScheme defaultShapeScheme = RawShapeScheme(
    corners: RawCornerScale(
      extraSmall: 2,
      small: 4,
      medium: 8,
      large: 12,
      extraLarge: 16,
    ),
  );

  /// The style of every [CivicButton].
  final CivicStyle? primaryButtonStyle;

  /// The style of every [CivicButton.secondary], and of the button of a
  /// [CivicFileUpload].
  final CivicStyle? secondaryButtonStyle;

  /// The style of every [CivicButton.start].
  final CivicStyle? startButtonStyle;

  /// The style of every [CivicButton] with `isDestructiveAction`.
  final CivicStyle? destructiveButtonStyle;

  /// The style of every [CivicIconButton].
  final CivicStyle? iconButtonStyle;

  /// The style of every [CivicLink] and [CivicBackLink], and of the links of
  /// [CivicBreadcrumbs].
  final CivicStyle? linkStyle;

  /// The style of every [CivicTextField], [CivicDateInput],
  /// [CivicPasswordField], [CivicSearchField] and [CivicCombobox].
  final CivicStyle? textFieldStyle;

  /// The style of the button of every [CivicSearchField].
  final CivicStyle? searchButtonStyle;

  /// The style of every [CivicSelect].
  final CivicStyle? selectStyle;

  /// The style of every [CivicCheckbox].
  final CivicStyle? checkboxStyle;

  /// The style of every [CivicRadio].
  final CivicStyle? radioStyle;

  /// The style of every [CivicSwitch].
  final CivicStyle? switchStyle;

  /// The style of every [CivicTabBar].
  final CivicStyle? tabStyle;

  /// The style of every [CivicNavigationBar] and [CivicSideNavigation].
  final CivicStyle? navigationStyle;

  /// The style of every [CivicTopBar].
  final CivicStyle? topBarStyle;

  /// The style of the numbers of every [CivicPagination].
  final CivicStyle? paginationStyle;

  /// The style of every [CivicListRow].
  final CivicStyle? listRowStyle;

  /// The style of every [CivicTag].
  final CivicStyle? tagStyle;

  /// The style of every [CivicDetails].
  final CivicStyle? detailsStyle;

  /// The style of every [CivicTable].
  final CivicStyle? tableStyle;

  /// The style of every [CivicSummaryList] and [CivicSummaryCard].
  final CivicStyle? summaryListStyle;

  /// The style of every [CivicTimeline].
  final CivicStyle? timelineStyle;

  /// The style of every [CivicSwap].
  final CivicStyle? swapStyle;

  /// The style of every [CivicAnimatedRows].
  final CivicStyle? animatedRowsStyle;

  /// The style of every [CivicCounter].
  final CivicStyle? counterStyle;

  /// The style of every [CivicArrivingText].
  final CivicStyle? arrivingTextStyle;

  /// The style of every [CivicFollowEnd].
  final CivicStyle? followEndStyle;

  /// The style of every [CivicWorkMark].
  final CivicStyle? workMarkStyle;

  /// The style of every [CivicCodeBlock].
  final CivicStyle? codeBlockStyle;

  /// The style of every [CivicSoundBars].
  final CivicStyle? soundBarsStyle;

  /// The style of every [CivicSlideToConfirm] and [CivicHoldToConfirm].
  final CivicStyle? confirmStyle;

  /// The style of the list of every [CivicMentions], over [menuStyle].
  final CivicStyle? mentionsStyle;

  /// The style of the cards of every [CivicBoard].
  final CivicStyle? boardStyle;

  /// The style of the bars of [showCivicImageViewer].
  final CivicStyle? imageViewerStyle;

  /// The style of every [CivicInset] and [CivicWarning].
  final CivicStyle? insetStyle;

  /// The style of every [CivicConfirmationPanel].
  final CivicStyle? panelStyle;

  /// The style of every [CivicNotificationBanner].
  final CivicStyle? bannerStyle;

  /// The style of every [CivicErrorSummary].
  final CivicStyle? errorSummaryStyle;

  /// The style of every [CivicDialog].
  final CivicStyle? dialogStyle;

  /// The style of every [CivicToast].
  final CivicStyle? toastStyle;

  /// The style of every [CivicToggleGroup] and [CivicSegmentedControl].
  final CivicStyle? toggleStyle;

  /// The style of every [CivicChip].
  final CivicStyle? chipStyle;

  /// The style of every [CivicSlider] and [CivicRangeSlider].
  final CivicStyle? sliderStyle;

  /// The style of every [CivicRating].
  final CivicStyle? ratingStyle;

  /// The style of every [CivicCalendar], [CivicDatePicker] and
  /// [CivicDateRangePicker].
  final CivicStyle? calendarStyle;

  /// The style of every [CivicWheelPicker].
  final CivicStyle? wheelPickerStyle;

  /// The style of every [CivicColorPicker].
  final CivicStyle? colorPickerStyle;

  /// The style of every [CivicKbd].
  final CivicStyle? kbdStyle;

  /// The style of the menu of every [CivicMenu] and [CivicSplitButton].
  final CivicStyle? menuStyle;

  /// The style of every [CivicPopover].
  final CivicStyle? popoverStyle;

  /// The style of every [CivicTooltip].
  final CivicStyle? tooltipStyle;

  /// The style of every sheet: [showCivicBottomSheet], [showCivicSideSheet] and
  /// [showCivicActionSheet].
  final CivicStyle? sheetStyle;

  /// The style of every [showCivicCommandPalette].
  final CivicStyle? commandPaletteStyle;

  /// The style of every [CivicCard].
  final CivicStyle? cardStyle;

  /// The style of every [CivicAccordion].
  final CivicStyle? accordionStyle;

  /// The style of every [CivicStepIndicator].
  final CivicStyle? stepIndicatorStyle;

  /// The style of every [CivicPageDots].
  final CivicStyle? pageDotsStyle;

  /// The style of every [CivicCarousel].
  final CivicStyle? carouselStyle;

  /// The style of every [CivicScrollArea].
  final CivicStyle? scrollAreaStyle;

  /// The style of every [CivicSplitView].
  final CivicStyle? splitViewStyle;

  /// The style of every [CivicReorderableList].
  final CivicStyle? reorderableListStyle;

  /// The style of every [CivicSwipeActions].
  final CivicStyle? swipeActionsStyle;

  /// The style of every [CivicTree].
  final CivicStyle? treeStyle;

  /// The style of every [CivicAvatar] and [CivicAvatarGroup].
  final CivicStyle? avatarStyle;

  /// The style of every [CivicBadge].
  final CivicStyle? badgeStyle;

  /// The style of every [CivicImage].
  final CivicStyle? imageStyle;

  /// The style of every [CivicKeyFigure].
  final CivicStyle? keyFigureStyle;

  /// The style of every [CivicSpinner].
  final CivicStyle? spinnerStyle;

  /// The style of every [CivicProgressBar].
  final CivicStyle? progressBarStyle;

  /// The style of every [CivicSkeleton].
  final CivicStyle? skeletonStyle;

  /// The style of every [CivicMeter].
  final CivicStyle? meterStyle;

  /// The style of every [CivicLineChart], [CivicBarChart], [CivicAreaChart] and
  /// [CivicSparkline].
  final CivicStyle? chartStyle;

  /// The style of every [CivicPieChart].
  final CivicStyle? pieChartStyle;

  /// The style of every [CivicPullToRefresh].
  final CivicStyle? pullToRefreshStyle;

  /// The style of every [CivicActionBar].
  final CivicStyle? actionBarStyle;

  /// The style of every [CivicSectionHeader].
  final CivicStyle? sectionHeaderStyle;

  /// The style of every [CivicPageHeading].
  final CivicStyle? pageHeadingStyle;

  /// The style of every [CivicAmount].
  final CivicStyle? amountStyle;

  /// The style of every [CivicEmptyState].
  final CivicStyle? emptyStateStyle;

  /// The style of every [CivicListGroup].
  final CivicStyle? listGroupStyle;

  /// The style of every [CivicBreadcrumbs]; its links use [linkStyle].
  final CivicStyle? breadcrumbsStyle;

  /// The style of every [CivicBackLink], over [linkStyle].
  final CivicStyle? backLinkStyle;

  /// The style of every [CivicFileUpload].
  final CivicStyle? fileUploadStyle;

  /// The style of every [CivicFieldset].
  final CivicStyle? fieldsetStyle;

  /// The style of every [CivicRadioDivider], [CivicMenuDivider] and
  /// [CivicSectionBreak].
  final CivicStyle? dividerStyle;

  /// Whether it is a dark theme.
  bool get isDark => brightness == Brightness.dark;

  /// The background and the text colour of [tone].
  (Color, Color) toneOf(CivicTone tone) => tones[tone]!;

  /// A copy with [change] applied to the text styles for phones and for wider
  /// windows.
  ///
  /// ```dart
  /// final big = theme.mapText((text) => text.apply(fontSizeFactor: 1.2));
  /// ```
  CivicThemeData mapText(CivicTextTheme Function(CivicTextTheme text) change) =>
      copyWith(text: change(text), compactText: change(compactText));

  /// A copy with the given values replaced.
  CivicThemeData copyWith({
    Brightness? brightness,
    Color? scaffoldBackground,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? textDisabled,
    Color? action,
    Color? onAction,
    Color? actionEdge,
    Color? secondaryFill,
    Color? onSecondary,
    Color? secondaryEdge,
    Color? buttonFill,
    Color? onButtonFill,
    Color? buttonEdge,
    Color? destructiveFill,
    Color? onDestructiveFill,
    Color? destructiveEdge,
    Color? floatingEdge,
    Color? danger,
    Color? onDanger,
    Color? dangerEdge,
    Color? success,
    Color? onSuccess,
    Color? border,
    Color? rule,
    Color? focus,
    Color? onFocus,
    Color? disabledFill,
    Map<CivicTone, (Color, Color)>? tones,
    CivicTextTheme? text,
    CivicTextTheme? compactText,
    RawTapTargets? tapTargets,
    CivicEdge? edge,
    CivicUnderline? underline,
    BorderSide? fieldSide,
    double? noticeRule,
    double? controlHeight,
    RawDensity? density,
    CivicTabForm? tabForm,
    CivicTagForm? tagForm,
    double? measure,
    RawSpacing? spacing,
    CivicMotion? motion,
    RawGlyphs? glyphs,
    RawThemeExtensions? extensions,
    RawTypeface? typeface,
    RawShapeScheme? shapeScheme,
    CivicStyle? primaryButtonStyle,
    CivicStyle? secondaryButtonStyle,
    CivicStyle? startButtonStyle,
    CivicStyle? destructiveButtonStyle,
    CivicStyle? iconButtonStyle,
    CivicStyle? linkStyle,
    CivicStyle? textFieldStyle,
    CivicStyle? searchButtonStyle,
    CivicStyle? selectStyle,
    CivicStyle? checkboxStyle,
    CivicStyle? radioStyle,
    CivicStyle? switchStyle,
    CivicStyle? tabStyle,
    CivicStyle? navigationStyle,
    CivicStyle? topBarStyle,
    CivicStyle? paginationStyle,
    CivicStyle? listRowStyle,
    CivicStyle? tagStyle,
    CivicStyle? detailsStyle,
    CivicStyle? tableStyle,
    CivicStyle? summaryListStyle,
    CivicStyle? timelineStyle,
    CivicStyle? swapStyle,
    CivicStyle? animatedRowsStyle,
    CivicStyle? counterStyle,
    CivicStyle? arrivingTextStyle,
    CivicStyle? followEndStyle,
    CivicStyle? workMarkStyle,
    CivicStyle? codeBlockStyle,
    CivicStyle? soundBarsStyle,
    CivicStyle? confirmStyle,
    CivicStyle? mentionsStyle,
    CivicStyle? boardStyle,
    CivicStyle? imageViewerStyle,
    CivicStyle? insetStyle,
    CivicStyle? panelStyle,
    CivicStyle? bannerStyle,
    CivicStyle? errorSummaryStyle,
    CivicStyle? dialogStyle,
    CivicStyle? toastStyle,
    CivicStyle? toggleStyle,
    CivicStyle? chipStyle,
    CivicStyle? sliderStyle,
    CivicStyle? ratingStyle,
    CivicStyle? calendarStyle,
    CivicStyle? wheelPickerStyle,
    CivicStyle? colorPickerStyle,
    CivicStyle? kbdStyle,
    CivicStyle? menuStyle,
    CivicStyle? popoverStyle,
    CivicStyle? tooltipStyle,
    CivicStyle? sheetStyle,
    CivicStyle? commandPaletteStyle,
    CivicStyle? cardStyle,
    CivicStyle? accordionStyle,
    CivicStyle? stepIndicatorStyle,
    CivicStyle? pageDotsStyle,
    CivicStyle? carouselStyle,
    CivicStyle? scrollAreaStyle,
    CivicStyle? splitViewStyle,
    CivicStyle? reorderableListStyle,
    CivicStyle? swipeActionsStyle,
    CivicStyle? treeStyle,
    CivicStyle? avatarStyle,
    CivicStyle? badgeStyle,
    CivicStyle? imageStyle,
    CivicStyle? keyFigureStyle,
    CivicStyle? spinnerStyle,
    CivicStyle? progressBarStyle,
    CivicStyle? skeletonStyle,
    CivicStyle? meterStyle,
    CivicStyle? chartStyle,
    CivicStyle? pieChartStyle,
    CivicStyle? pullToRefreshStyle,
    CivicStyle? actionBarStyle,
    CivicStyle? sectionHeaderStyle,
    CivicStyle? pageHeadingStyle,
    CivicStyle? amountStyle,
    CivicStyle? emptyStateStyle,
    CivicStyle? listGroupStyle,
    CivicStyle? breadcrumbsStyle,
    CivicStyle? backLinkStyle,
    CivicStyle? fileUploadStyle,
    CivicStyle? fieldsetStyle,
    CivicStyle? dividerStyle,
  }) {
    return CivicThemeData(
      brightness: brightness ?? this.brightness,
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textDisabled: textDisabled ?? this.textDisabled,
      action: action ?? this.action,
      onAction: onAction ?? this.onAction,
      actionEdge: actionEdge ?? this.actionEdge,
      secondaryFill: secondaryFill ?? this.secondaryFill,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryEdge: secondaryEdge ?? this.secondaryEdge,
      buttonFill: buttonFill ?? this.buttonFill,
      onButtonFill: onButtonFill ?? this.onButtonFill,
      buttonEdge: buttonEdge ?? this.buttonEdge,
      destructiveFill: destructiveFill ?? this.destructiveFill,
      onDestructiveFill: onDestructiveFill ?? this.onDestructiveFill,
      destructiveEdge: destructiveEdge ?? this.destructiveEdge,
      floatingEdge: floatingEdge ?? this.floatingEdge,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
      dangerEdge: dangerEdge ?? this.dangerEdge,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      border: border ?? this.border,
      rule: rule ?? this.rule,
      focus: focus ?? this.focus,
      onFocus: onFocus ?? this.onFocus,
      disabledFill: disabledFill ?? this.disabledFill,
      tones: tones ?? this.tones,
      text: text ?? this.text,
      compactText: compactText ?? this.compactText,
      tapTargets: tapTargets ?? this.tapTargets,
      edge: edge ?? this.edge,
      underline: underline ?? this.underline,
      fieldSide: fieldSide ?? this.fieldSide,
      noticeRule: noticeRule ?? this.noticeRule,
      controlHeight: controlHeight ?? _ownControlHeight,
      density: density ?? this.density,
      tabForm: tabForm ?? this.tabForm,
      tagForm: tagForm ?? this.tagForm,
      measure: measure ?? this.measure,
      spacing: spacing ?? this.spacing,
      motion: motion ?? this.motion,
      glyphs: this.glyphs.merge(glyphs),
      extensions: extensions ?? this.extensions,
      typeface: typeface ?? this.typeface,
      shapeScheme: shapeScheme ?? this.shapeScheme,
      primaryButtonStyle: primaryButtonStyle ?? this.primaryButtonStyle,
      secondaryButtonStyle: secondaryButtonStyle ?? this.secondaryButtonStyle,
      startButtonStyle: startButtonStyle ?? this.startButtonStyle,
      destructiveButtonStyle:
          destructiveButtonStyle ?? this.destructiveButtonStyle,
      iconButtonStyle: iconButtonStyle ?? this.iconButtonStyle,
      linkStyle: linkStyle ?? this.linkStyle,
      textFieldStyle: textFieldStyle ?? this.textFieldStyle,
      searchButtonStyle: searchButtonStyle ?? this.searchButtonStyle,
      selectStyle: selectStyle ?? this.selectStyle,
      checkboxStyle: checkboxStyle ?? this.checkboxStyle,
      radioStyle: radioStyle ?? this.radioStyle,
      switchStyle: switchStyle ?? this.switchStyle,
      tabStyle: tabStyle ?? this.tabStyle,
      navigationStyle: navigationStyle ?? this.navigationStyle,
      topBarStyle: topBarStyle ?? this.topBarStyle,
      paginationStyle: paginationStyle ?? this.paginationStyle,
      listRowStyle: listRowStyle ?? this.listRowStyle,
      tagStyle: tagStyle ?? this.tagStyle,
      detailsStyle: detailsStyle ?? this.detailsStyle,
      tableStyle: tableStyle ?? this.tableStyle,
      summaryListStyle: summaryListStyle ?? this.summaryListStyle,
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
      boardStyle: boardStyle ?? this.boardStyle,
      imageViewerStyle: imageViewerStyle ?? this.imageViewerStyle,
      insetStyle: insetStyle ?? this.insetStyle,
      panelStyle: panelStyle ?? this.panelStyle,
      bannerStyle: bannerStyle ?? this.bannerStyle,
      errorSummaryStyle: errorSummaryStyle ?? this.errorSummaryStyle,
      dialogStyle: dialogStyle ?? this.dialogStyle,
      toastStyle: toastStyle ?? this.toastStyle,
      toggleStyle: toggleStyle ?? this.toggleStyle,
      chipStyle: chipStyle ?? this.chipStyle,
      sliderStyle: sliderStyle ?? this.sliderStyle,
      ratingStyle: ratingStyle ?? this.ratingStyle,
      calendarStyle: calendarStyle ?? this.calendarStyle,
      wheelPickerStyle: wheelPickerStyle ?? this.wheelPickerStyle,
      colorPickerStyle: colorPickerStyle ?? this.colorPickerStyle,
      kbdStyle: kbdStyle ?? this.kbdStyle,
      menuStyle: menuStyle ?? this.menuStyle,
      popoverStyle: popoverStyle ?? this.popoverStyle,
      tooltipStyle: tooltipStyle ?? this.tooltipStyle,
      sheetStyle: sheetStyle ?? this.sheetStyle,
      commandPaletteStyle: commandPaletteStyle ?? this.commandPaletteStyle,
      cardStyle: cardStyle ?? this.cardStyle,
      accordionStyle: accordionStyle ?? this.accordionStyle,
      stepIndicatorStyle: stepIndicatorStyle ?? this.stepIndicatorStyle,
      pageDotsStyle: pageDotsStyle ?? this.pageDotsStyle,
      carouselStyle: carouselStyle ?? this.carouselStyle,
      scrollAreaStyle: scrollAreaStyle ?? this.scrollAreaStyle,
      splitViewStyle: splitViewStyle ?? this.splitViewStyle,
      reorderableListStyle: reorderableListStyle ?? this.reorderableListStyle,
      swipeActionsStyle: swipeActionsStyle ?? this.swipeActionsStyle,
      treeStyle: treeStyle ?? this.treeStyle,
      avatarStyle: avatarStyle ?? this.avatarStyle,
      badgeStyle: badgeStyle ?? this.badgeStyle,
      imageStyle: imageStyle ?? this.imageStyle,
      keyFigureStyle: keyFigureStyle ?? this.keyFigureStyle,
      spinnerStyle: spinnerStyle ?? this.spinnerStyle,
      progressBarStyle: progressBarStyle ?? this.progressBarStyle,
      skeletonStyle: skeletonStyle ?? this.skeletonStyle,
      meterStyle: meterStyle ?? this.meterStyle,
      chartStyle: chartStyle ?? this.chartStyle,
      pieChartStyle: pieChartStyle ?? this.pieChartStyle,
      pullToRefreshStyle: pullToRefreshStyle ?? this.pullToRefreshStyle,
      actionBarStyle: actionBarStyle ?? this.actionBarStyle,
      sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
      pageHeadingStyle: pageHeadingStyle ?? this.pageHeadingStyle,
      amountStyle: amountStyle ?? this.amountStyle,
      emptyStateStyle: emptyStateStyle ?? this.emptyStateStyle,
      listGroupStyle: listGroupStyle ?? this.listGroupStyle,
      breadcrumbsStyle: breadcrumbsStyle ?? this.breadcrumbsStyle,
      backLinkStyle: backLinkStyle ?? this.backLinkStyle,
      fileUploadStyle: fileUploadStyle ?? this.fileUploadStyle,
      fieldsetStyle: fieldsetStyle ?? this.fieldsetStyle,
      dividerStyle: dividerStyle ?? this.dividerStyle,
    );
  }

  /// Between [a] and [b].
  static CivicThemeData lerp(CivicThemeData a, CivicThemeData b, double t) {
    if (identical(a, b)) return a;
    Color c(Color x, Color y) => Color.lerp(x, y, t)!;
    final tones = {
      for (final tone in CivicTone.values)
        tone: (
          c(a.toneOf(tone).$1, b.toneOf(tone).$1),
          c(a.toneOf(tone).$2, b.toneOf(tone).$2),
        ),
    };
    return CivicThemeData(
      brightness: t < 0.5 ? a.brightness : b.brightness,
      scaffoldBackground: c(a.scaffoldBackground, b.scaffoldBackground),
      background: c(a.background, b.background),
      surface: c(a.surface, b.surface),
      textPrimary: c(a.textPrimary, b.textPrimary),
      textSecondary: c(a.textSecondary, b.textSecondary),
      textDisabled: c(a.textDisabled, b.textDisabled),
      action: c(a.action, b.action),
      onAction: c(a.onAction, b.onAction),
      actionEdge: c(a.actionEdge, b.actionEdge),
      secondaryFill: c(a.secondaryFill, b.secondaryFill),
      onSecondary: c(a.onSecondary, b.onSecondary),
      secondaryEdge: c(a.secondaryEdge, b.secondaryEdge),
      buttonFill: c(a.buttonFill, b.buttonFill),
      onButtonFill: c(a.onButtonFill, b.onButtonFill),
      buttonEdge: c(a.buttonEdge, b.buttonEdge),
      destructiveFill: c(a.destructiveFill, b.destructiveFill),
      onDestructiveFill: c(a.onDestructiveFill, b.onDestructiveFill),
      destructiveEdge: c(a.destructiveEdge, b.destructiveEdge),
      floatingEdge: c(a.floatingEdge, b.floatingEdge),
      danger: c(a.danger, b.danger),
      onDanger: c(a.onDanger, b.onDanger),
      dangerEdge: c(a.dangerEdge, b.dangerEdge),
      success: c(a.success, b.success),
      onSuccess: c(a.onSuccess, b.onSuccess),
      border: c(a.border, b.border),
      rule: c(a.rule, b.rule),
      focus: c(a.focus, b.focus),
      onFocus: c(a.onFocus, b.onFocus),
      disabledFill: c(a.disabledFill, b.disabledFill),
      tones: tones,
      text: CivicTextTheme.lerp(a.text, b.text, t),
      compactText: CivicTextTheme.lerp(a.compactText, b.compactText, t),
      tapTargets: t < 0.5 ? a.tapTargets : b.tapTargets,
      edge: CivicEdge.lerp(a.edge, b.edge, t),
      underline: CivicUnderline.lerp(a.underline, b.underline, t),
      fieldSide: a.fieldSide == null || b.fieldSide == null
          ? (t < 0.5 ? a.fieldSide : b.fieldSide)
          : BorderSide.lerp(a.fieldSide!, b.fieldSide!, t),
      noticeRule: lerpDouble(a.noticeRule, b.noticeRule, t)!,
      controlHeight: a._ownControlHeight == null && b._ownControlHeight == null
          ? null
          : lerpDouble(a.controlHeight, b.controlHeight, t),
      density: RawDensity.lerp(a.density, b.density, t),
      tabForm: t < 0.5 ? a.tabForm : b.tabForm,
      tagForm: t < 0.5 ? a.tagForm : b.tagForm,
      measure: lerpDouble(a.measure, b.measure, t)!,
      spacing: RawSpacing.lerp(a.spacing, b.spacing, t),
      motion: CivicMotion.lerp(a.motion, b.motion, t),
      glyphs: RawGlyphs.lerp(a.glyphs, b.glyphs, t),
      extensions: RawThemeExtensions.lerp(a.extensions, b.extensions, t),
      typeface: RawTypeface.lerp(a.typeface, b.typeface, t),
      shapeScheme: RawShapeScheme.lerp(a.shapeScheme, b.shapeScheme, t),
      primaryButtonStyle: RawStyle.lerp(
        a.primaryButtonStyle,
        b.primaryButtonStyle,
        t,
      ),
      secondaryButtonStyle: RawStyle.lerp(
        a.secondaryButtonStyle,
        b.secondaryButtonStyle,
        t,
      ),
      startButtonStyle: RawStyle.lerp(
        a.startButtonStyle,
        b.startButtonStyle,
        t,
      ),
      destructiveButtonStyle: RawStyle.lerp(
        a.destructiveButtonStyle,
        b.destructiveButtonStyle,
        t,
      ),
      iconButtonStyle: RawStyle.lerp(a.iconButtonStyle, b.iconButtonStyle, t),
      linkStyle: RawStyle.lerp(a.linkStyle, b.linkStyle, t),
      textFieldStyle: RawStyle.lerp(a.textFieldStyle, b.textFieldStyle, t),
      searchButtonStyle: RawStyle.lerp(
        a.searchButtonStyle,
        b.searchButtonStyle,
        t,
      ),
      selectStyle: RawStyle.lerp(a.selectStyle, b.selectStyle, t),
      checkboxStyle: RawStyle.lerp(a.checkboxStyle, b.checkboxStyle, t),
      radioStyle: RawStyle.lerp(a.radioStyle, b.radioStyle, t),
      switchStyle: RawStyle.lerp(a.switchStyle, b.switchStyle, t),
      tabStyle: RawStyle.lerp(a.tabStyle, b.tabStyle, t),
      navigationStyle: RawStyle.lerp(a.navigationStyle, b.navigationStyle, t),
      topBarStyle: RawStyle.lerp(a.topBarStyle, b.topBarStyle, t),
      paginationStyle: RawStyle.lerp(a.paginationStyle, b.paginationStyle, t),
      listRowStyle: RawStyle.lerp(a.listRowStyle, b.listRowStyle, t),
      tagStyle: RawStyle.lerp(a.tagStyle, b.tagStyle, t),
      detailsStyle: RawStyle.lerp(a.detailsStyle, b.detailsStyle, t),
      tableStyle: RawStyle.lerp(a.tableStyle, b.tableStyle, t),
      summaryListStyle: RawStyle.lerp(
        a.summaryListStyle,
        b.summaryListStyle,
        t,
      ),
      timelineStyle: RawStyle.lerp(a.timelineStyle, b.timelineStyle, t),
      swapStyle: RawStyle.lerp(a.swapStyle, b.swapStyle, t),
      animatedRowsStyle: RawStyle.lerp(
        a.animatedRowsStyle,
        b.animatedRowsStyle,
        t,
      ),
      counterStyle: RawStyle.lerp(a.counterStyle, b.counterStyle, t),
      arrivingTextStyle: RawStyle.lerp(
        a.arrivingTextStyle,
        b.arrivingTextStyle,
        t,
      ),
      followEndStyle: RawStyle.lerp(a.followEndStyle, b.followEndStyle, t),
      workMarkStyle: RawStyle.lerp(a.workMarkStyle, b.workMarkStyle, t),
      codeBlockStyle: RawStyle.lerp(a.codeBlockStyle, b.codeBlockStyle, t),
      soundBarsStyle: RawStyle.lerp(a.soundBarsStyle, b.soundBarsStyle, t),
      confirmStyle: RawStyle.lerp(a.confirmStyle, b.confirmStyle, t),
      mentionsStyle: RawStyle.lerp(a.mentionsStyle, b.mentionsStyle, t),
      boardStyle: RawStyle.lerp(a.boardStyle, b.boardStyle, t),
      imageViewerStyle: RawStyle.lerp(
        a.imageViewerStyle,
        b.imageViewerStyle,
        t,
      ),
      insetStyle: RawStyle.lerp(a.insetStyle, b.insetStyle, t),
      panelStyle: RawStyle.lerp(a.panelStyle, b.panelStyle, t),
      bannerStyle: RawStyle.lerp(a.bannerStyle, b.bannerStyle, t),
      errorSummaryStyle: RawStyle.lerp(
        a.errorSummaryStyle,
        b.errorSummaryStyle,
        t,
      ),
      dialogStyle: RawStyle.lerp(a.dialogStyle, b.dialogStyle, t),
      toastStyle: RawStyle.lerp(a.toastStyle, b.toastStyle, t),
      toggleStyle: RawStyle.lerp(a.toggleStyle, b.toggleStyle, t),
      chipStyle: RawStyle.lerp(a.chipStyle, b.chipStyle, t),
      sliderStyle: RawStyle.lerp(a.sliderStyle, b.sliderStyle, t),
      ratingStyle: RawStyle.lerp(a.ratingStyle, b.ratingStyle, t),
      calendarStyle: RawStyle.lerp(a.calendarStyle, b.calendarStyle, t),
      wheelPickerStyle: RawStyle.lerp(
        a.wheelPickerStyle,
        b.wheelPickerStyle,
        t,
      ),
      colorPickerStyle: RawStyle.lerp(
        a.colorPickerStyle,
        b.colorPickerStyle,
        t,
      ),
      kbdStyle: RawStyle.lerp(a.kbdStyle, b.kbdStyle, t),
      menuStyle: RawStyle.lerp(a.menuStyle, b.menuStyle, t),
      popoverStyle: RawStyle.lerp(a.popoverStyle, b.popoverStyle, t),
      tooltipStyle: RawStyle.lerp(a.tooltipStyle, b.tooltipStyle, t),
      sheetStyle: RawStyle.lerp(a.sheetStyle, b.sheetStyle, t),
      commandPaletteStyle: RawStyle.lerp(
        a.commandPaletteStyle,
        b.commandPaletteStyle,
        t,
      ),
      cardStyle: RawStyle.lerp(a.cardStyle, b.cardStyle, t),
      accordionStyle: RawStyle.lerp(a.accordionStyle, b.accordionStyle, t),
      stepIndicatorStyle: RawStyle.lerp(
        a.stepIndicatorStyle,
        b.stepIndicatorStyle,
        t,
      ),
      pageDotsStyle: RawStyle.lerp(a.pageDotsStyle, b.pageDotsStyle, t),
      carouselStyle: RawStyle.lerp(a.carouselStyle, b.carouselStyle, t),
      scrollAreaStyle: RawStyle.lerp(a.scrollAreaStyle, b.scrollAreaStyle, t),
      splitViewStyle: RawStyle.lerp(a.splitViewStyle, b.splitViewStyle, t),
      reorderableListStyle: RawStyle.lerp(
        a.reorderableListStyle,
        b.reorderableListStyle,
        t,
      ),
      swipeActionsStyle: RawStyle.lerp(
        a.swipeActionsStyle,
        b.swipeActionsStyle,
        t,
      ),
      treeStyle: RawStyle.lerp(a.treeStyle, b.treeStyle, t),
      avatarStyle: RawStyle.lerp(a.avatarStyle, b.avatarStyle, t),
      badgeStyle: RawStyle.lerp(a.badgeStyle, b.badgeStyle, t),
      imageStyle: RawStyle.lerp(a.imageStyle, b.imageStyle, t),
      keyFigureStyle: RawStyle.lerp(a.keyFigureStyle, b.keyFigureStyle, t),
      spinnerStyle: RawStyle.lerp(a.spinnerStyle, b.spinnerStyle, t),
      progressBarStyle: RawStyle.lerp(
        a.progressBarStyle,
        b.progressBarStyle,
        t,
      ),
      skeletonStyle: RawStyle.lerp(a.skeletonStyle, b.skeletonStyle, t),
      meterStyle: RawStyle.lerp(a.meterStyle, b.meterStyle, t),
      chartStyle: RawStyle.lerp(a.chartStyle, b.chartStyle, t),
      pieChartStyle: RawStyle.lerp(a.pieChartStyle, b.pieChartStyle, t),
      pullToRefreshStyle: RawStyle.lerp(
        a.pullToRefreshStyle,
        b.pullToRefreshStyle,
        t,
      ),
      actionBarStyle: RawStyle.lerp(a.actionBarStyle, b.actionBarStyle, t),
      sectionHeaderStyle: RawStyle.lerp(
        a.sectionHeaderStyle,
        b.sectionHeaderStyle,
        t,
      ),
      pageHeadingStyle: RawStyle.lerp(
        a.pageHeadingStyle,
        b.pageHeadingStyle,
        t,
      ),
      amountStyle: RawStyle.lerp(a.amountStyle, b.amountStyle, t),
      emptyStateStyle: RawStyle.lerp(a.emptyStateStyle, b.emptyStateStyle, t),
      listGroupStyle: RawStyle.lerp(a.listGroupStyle, b.listGroupStyle, t),
      breadcrumbsStyle: RawStyle.lerp(
        a.breadcrumbsStyle,
        b.breadcrumbsStyle,
        t,
      ),
      backLinkStyle: RawStyle.lerp(a.backLinkStyle, b.backLinkStyle, t),
      fileUploadStyle: RawStyle.lerp(a.fileUploadStyle, b.fileUploadStyle, t),
      fieldsetStyle: RawStyle.lerp(a.fieldsetStyle, b.fieldsetStyle, t),
      dividerStyle: RawStyle.lerp(a.dividerStyle, b.dividerStyle, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CivicThemeData &&
      other.brightness == brightness &&
      other.scaffoldBackground == scaffoldBackground &&
      other.background == background &&
      other.surface == surface &&
      other.textPrimary == textPrimary &&
      other.textSecondary == textSecondary &&
      other.textDisabled == textDisabled &&
      other.action == action &&
      other.onAction == onAction &&
      other.actionEdge == actionEdge &&
      other.secondaryFill == secondaryFill &&
      other.onSecondary == onSecondary &&
      other.secondaryEdge == secondaryEdge &&
      other.buttonFill == buttonFill &&
      other.onButtonFill == onButtonFill &&
      other.buttonEdge == buttonEdge &&
      other.destructiveFill == destructiveFill &&
      other.onDestructiveFill == onDestructiveFill &&
      other.destructiveEdge == destructiveEdge &&
      other.floatingEdge == floatingEdge &&
      other.danger == danger &&
      other.onDanger == onDanger &&
      other.dangerEdge == dangerEdge &&
      other.success == success &&
      other.onSuccess == onSuccess &&
      other.border == border &&
      other.rule == rule &&
      other.focus == focus &&
      other.onFocus == onFocus &&
      other.disabledFill == disabledFill &&
      mapEquals(other.tones, tones) &&
      other.text == text &&
      other.compactText == compactText &&
      other.tapTargets == tapTargets &&
      other.edge == edge &&
      other.underline == underline &&
      other.fieldSide == fieldSide &&
      other.noticeRule == noticeRule &&
      other._ownControlHeight == _ownControlHeight &&
      other.density == density &&
      other.tabForm == tabForm &&
      other.tagForm == tagForm &&
      other.measure == measure &&
      other.spacing == spacing &&
      other.motion == motion &&
      other.glyphs == glyphs &&
      other.extensions == extensions &&
      other.typeface == typeface &&
      other.shapeScheme == shapeScheme &&
      other.primaryButtonStyle == primaryButtonStyle &&
      other.secondaryButtonStyle == secondaryButtonStyle &&
      other.startButtonStyle == startButtonStyle &&
      other.destructiveButtonStyle == destructiveButtonStyle &&
      other.iconButtonStyle == iconButtonStyle &&
      other.linkStyle == linkStyle &&
      other.textFieldStyle == textFieldStyle &&
      other.searchButtonStyle == searchButtonStyle &&
      other.selectStyle == selectStyle &&
      other.checkboxStyle == checkboxStyle &&
      other.radioStyle == radioStyle &&
      other.switchStyle == switchStyle &&
      other.tabStyle == tabStyle &&
      other.navigationStyle == navigationStyle &&
      other.topBarStyle == topBarStyle &&
      other.paginationStyle == paginationStyle &&
      other.listRowStyle == listRowStyle &&
      other.tagStyle == tagStyle &&
      other.detailsStyle == detailsStyle &&
      other.tableStyle == tableStyle &&
      other.summaryListStyle == summaryListStyle &&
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
      other.boardStyle == boardStyle &&
      other.imageViewerStyle == imageViewerStyle &&
      other.insetStyle == insetStyle &&
      other.panelStyle == panelStyle &&
      other.bannerStyle == bannerStyle &&
      other.errorSummaryStyle == errorSummaryStyle &&
      other.dialogStyle == dialogStyle &&
      other.toastStyle == toastStyle &&
      other.toggleStyle == toggleStyle &&
      other.chipStyle == chipStyle &&
      other.sliderStyle == sliderStyle &&
      other.ratingStyle == ratingStyle &&
      other.calendarStyle == calendarStyle &&
      other.wheelPickerStyle == wheelPickerStyle &&
      other.colorPickerStyle == colorPickerStyle &&
      other.kbdStyle == kbdStyle &&
      other.menuStyle == menuStyle &&
      other.popoverStyle == popoverStyle &&
      other.tooltipStyle == tooltipStyle &&
      other.sheetStyle == sheetStyle &&
      other.commandPaletteStyle == commandPaletteStyle &&
      other.cardStyle == cardStyle &&
      other.accordionStyle == accordionStyle &&
      other.stepIndicatorStyle == stepIndicatorStyle &&
      other.pageDotsStyle == pageDotsStyle &&
      other.carouselStyle == carouselStyle &&
      other.scrollAreaStyle == scrollAreaStyle &&
      other.splitViewStyle == splitViewStyle &&
      other.reorderableListStyle == reorderableListStyle &&
      other.swipeActionsStyle == swipeActionsStyle &&
      other.treeStyle == treeStyle &&
      other.avatarStyle == avatarStyle &&
      other.badgeStyle == badgeStyle &&
      other.imageStyle == imageStyle &&
      other.keyFigureStyle == keyFigureStyle &&
      other.spinnerStyle == spinnerStyle &&
      other.progressBarStyle == progressBarStyle &&
      other.skeletonStyle == skeletonStyle &&
      other.meterStyle == meterStyle &&
      other.chartStyle == chartStyle &&
      other.pieChartStyle == pieChartStyle &&
      other.pullToRefreshStyle == pullToRefreshStyle &&
      other.actionBarStyle == actionBarStyle &&
      other.sectionHeaderStyle == sectionHeaderStyle &&
      other.pageHeadingStyle == pageHeadingStyle &&
      other.amountStyle == amountStyle &&
      other.emptyStateStyle == emptyStateStyle &&
      other.listGroupStyle == listGroupStyle &&
      other.breadcrumbsStyle == breadcrumbsStyle &&
      other.backLinkStyle == backLinkStyle &&
      other.fileUploadStyle == fileUploadStyle &&
      other.fieldsetStyle == fieldsetStyle &&
      other.dividerStyle == dividerStyle;

  @override
  int get hashCode => Object.hashAll([
    brightness,
    scaffoldBackground,
    background,
    surface,
    textPrimary,
    textSecondary,
    textDisabled,
    action,
    onAction,
    actionEdge,
    secondaryFill,
    onSecondary,
    secondaryEdge,
    danger,
    buttonFill,
    onButtonFill,
    buttonEdge,
    destructiveFill,
    onDestructiveFill,
    destructiveEdge,
    floatingEdge,
    onDanger,
    dangerEdge,
    success,
    onSuccess,
    border,
    rule,
    focus,
    onFocus,
    disabledFill,
    Object.hashAll(tones.entries.map((e) => Object.hash(e.key, e.value))),
    text,
    compactText,
    tapTargets,
    shapeScheme,
    edge,
    underline,
    fieldSide,
    noticeRule,
    _ownControlHeight,
    density,
    tabForm,
    tagForm,
    measure,
    spacing,
    motion,
    glyphs,
    extensions,
    typeface,
    primaryButtonStyle,
    secondaryButtonStyle,
    startButtonStyle,
    destructiveButtonStyle,
    iconButtonStyle,
    linkStyle,
    textFieldStyle,
    searchButtonStyle,
    selectStyle,
    checkboxStyle,
    radioStyle,
    switchStyle,
    tabStyle,
    navigationStyle,
    topBarStyle,
    paginationStyle,
    listRowStyle,
    tagStyle,
    detailsStyle,
    tableStyle,
    summaryListStyle,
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
    boardStyle,
    imageViewerStyle,
    insetStyle,
    panelStyle,
    bannerStyle,
    errorSummaryStyle,
    dialogStyle,
    toastStyle,
    toggleStyle,
    chipStyle,
    sliderStyle,
    ratingStyle,
    calendarStyle,
    wheelPickerStyle,
    colorPickerStyle,
    kbdStyle,
    menuStyle,
    popoverStyle,
    tooltipStyle,
    sheetStyle,
    commandPaletteStyle,
    cardStyle,
    accordionStyle,
    stepIndicatorStyle,
    pageDotsStyle,
    carouselStyle,
    scrollAreaStyle,
    splitViewStyle,
    reorderableListStyle,
    swipeActionsStyle,
    treeStyle,
    avatarStyle,
    badgeStyle,
    imageStyle,
    keyFigureStyle,
    spinnerStyle,
    progressBarStyle,
    skeletonStyle,
    meterStyle,
    chartStyle,
    pieChartStyle,
    pullToRefreshStyle,
    actionBarStyle,
    sectionHeaderStyle,
    pageHeadingStyle,
    amountStyle,
    emptyStateStyle,
    listGroupStyle,
    breadcrumbsStyle,
    backLinkStyle,
    fileUploadStyle,
    fieldsetStyle,
    dividerStyle,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(EnumProperty<Brightness>('brightness', brightness));
    for (final (name, color) in [
      ('scaffoldBackground', scaffoldBackground),
      ('background', background),
      ('surface', surface),
      ('textPrimary', textPrimary),
      ('textSecondary', textSecondary),
      ('textDisabled', textDisabled),
      ('action', action),
      ('onAction', onAction),
      ('actionEdge', actionEdge),
      ('secondaryFill', secondaryFill),
      ('onSecondary', onSecondary),
      ('secondaryEdge', secondaryEdge),
      ('buttonFill', buttonFill),
      ('onButtonFill', onButtonFill),
      ('buttonEdge', buttonEdge),
      ('destructiveFill', destructiveFill),
      ('onDestructiveFill', onDestructiveFill),
      ('destructiveEdge', destructiveEdge),
      ('floatingEdge', floatingEdge),
      ('danger', danger),
      ('onDanger', onDanger),
      ('dangerEdge', dangerEdge),
      ('success', success),
      ('onSuccess', onSuccess),
      ('border', border),
      ('rule', rule),
      ('focus', focus),
      ('onFocus', onFocus),
      ('disabledFill', disabledFill),
    ]) {
      properties.add(ColorProperty(name, color));
    }
    properties
      ..add(DiagnosticsProperty<CivicTextTheme>('text', text))
      ..add(DiagnosticsProperty<CivicTextTheme>('compactText', compactText))
      ..add(DiagnosticsProperty<RawTapTargets>('tapTargets', tapTargets))
      ..add(
        DiagnosticsProperty<CivicEdge>(
          'edge',
          edge,
          defaultValue: const CivicEdge(),
        ),
      )
      ..add(
        DiagnosticsProperty<CivicUnderline>(
          'underline',
          underline,
          defaultValue: const CivicUnderline(),
        ),
      )
      ..add(
        DiagnosticsProperty<BorderSide>(
          'fieldSide',
          fieldSide,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<double>('noticeRule', noticeRule, defaultValue: 4),
      )
      ..add(
        DiagnosticsProperty<double>(
          'controlHeight',
          _ownControlHeight,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<RawDensity>(
          'density',
          density,
          defaultValue: RawDensity.standard,
        ),
      )
      ..add(
        EnumProperty<CivicTabForm>(
          'tabForm',
          tabForm,
          defaultValue: CivicTabForm.underlined,
        ),
      )
      ..add(
        EnumProperty<CivicTagForm>(
          'tagForm',
          tagForm,
          defaultValue: CivicTagForm.tinted,
        ),
      )
      ..add(
        DiagnosticsProperty<double>(
          'measure',
          measure,
          defaultValue: CivicLayout.readingWidth,
        ),
      )
      ..add(
        DiagnosticsProperty<RawSpacing>(
          'spacing',
          spacing,
          defaultValue: RawSpacing.fallback,
        ),
      )
      ..add(
        DiagnosticsProperty<CivicMotion>(
          'motion',
          motion,
          defaultValue: CivicMotion.standard,
        ),
      )
      ..add(
        DiagnosticsProperty<RawGlyphs>(
          'glyphs',
          glyphs,
          defaultValue: CivicGlyphs.roles,
        ),
      )
      ..add(
        DiagnosticsProperty<RawThemeExtensions>(
          'extensions',
          extensions,
          defaultValue: RawThemeExtensions.empty,
        ),
      )
      ..add(
        DiagnosticsProperty<RawTypeface>(
          'typeface',
          typeface,
          defaultValue: CivicTextTheme.atkinson,
        ),
      )
      ..add(DiagnosticsProperty<RawShapeScheme>('shapeScheme', shapeScheme));
    for (final (name, style) in [
      ('primaryButtonStyle', primaryButtonStyle),
      ('secondaryButtonStyle', secondaryButtonStyle),
      ('startButtonStyle', startButtonStyle),
      ('destructiveButtonStyle', destructiveButtonStyle),
      ('iconButtonStyle', iconButtonStyle),
      ('linkStyle', linkStyle),
      ('textFieldStyle', textFieldStyle),
      ('searchButtonStyle', searchButtonStyle),
      ('selectStyle', selectStyle),
      ('checkboxStyle', checkboxStyle),
      ('radioStyle', radioStyle),
      ('switchStyle', switchStyle),
      ('tabStyle', tabStyle),
      ('navigationStyle', navigationStyle),
      ('topBarStyle', topBarStyle),
      ('paginationStyle', paginationStyle),
      ('listRowStyle', listRowStyle),
      ('tagStyle', tagStyle),
      ('detailsStyle', detailsStyle),
      ('tableStyle', tableStyle),
      ('summaryListStyle', summaryListStyle),
      ('timelineStyle', timelineStyle),
      ('swapStyle', swapStyle),
      ('animatedRowsStyle', animatedRowsStyle),
      ('counterStyle', counterStyle),
      ('arrivingTextStyle', arrivingTextStyle),
      ('followEndStyle', followEndStyle),
      ('workMarkStyle', workMarkStyle),
      ('codeBlockStyle', codeBlockStyle),
      ('soundBarsStyle', soundBarsStyle),
      ('confirmStyle', confirmStyle),
      ('mentionsStyle', mentionsStyle),
      ('boardStyle', boardStyle),
      ('imageViewerStyle', imageViewerStyle),
      ('insetStyle', insetStyle),
      ('panelStyle', panelStyle),
      ('bannerStyle', bannerStyle),
      ('errorSummaryStyle', errorSummaryStyle),
      ('dialogStyle', dialogStyle),
      ('toastStyle', toastStyle),
      ('toggleStyle', toggleStyle),
      ('chipStyle', chipStyle),
      ('sliderStyle', sliderStyle),
      ('ratingStyle', ratingStyle),
      ('calendarStyle', calendarStyle),
      ('wheelPickerStyle', wheelPickerStyle),
      ('colorPickerStyle', colorPickerStyle),
      ('kbdStyle', kbdStyle),
      ('menuStyle', menuStyle),
      ('popoverStyle', popoverStyle),
      ('tooltipStyle', tooltipStyle),
      ('sheetStyle', sheetStyle),
      ('commandPaletteStyle', commandPaletteStyle),
      ('cardStyle', cardStyle),
      ('accordionStyle', accordionStyle),
      ('stepIndicatorStyle', stepIndicatorStyle),
      ('pageDotsStyle', pageDotsStyle),
      ('carouselStyle', carouselStyle),
      ('scrollAreaStyle', scrollAreaStyle),
      ('splitViewStyle', splitViewStyle),
      ('reorderableListStyle', reorderableListStyle),
      ('swipeActionsStyle', swipeActionsStyle),
      ('treeStyle', treeStyle),
      ('avatarStyle', avatarStyle),
      ('badgeStyle', badgeStyle),
      ('imageStyle', imageStyle),
      ('keyFigureStyle', keyFigureStyle),
      ('spinnerStyle', spinnerStyle),
      ('progressBarStyle', progressBarStyle),
      ('skeletonStyle', skeletonStyle),
      ('meterStyle', meterStyle),
      ('chartStyle', chartStyle),
      ('pieChartStyle', pieChartStyle),
      ('pullToRefreshStyle', pullToRefreshStyle),
      ('actionBarStyle', actionBarStyle),
      ('sectionHeaderStyle', sectionHeaderStyle),
      ('pageHeadingStyle', pageHeadingStyle),
      ('amountStyle', amountStyle),
      ('emptyStateStyle', emptyStateStyle),
      ('listGroupStyle', listGroupStyle),
      ('breadcrumbsStyle', breadcrumbsStyle),
      ('backLinkStyle', backLinkStyle),
      ('fileUploadStyle', fileUploadStyle),
      ('fieldsetStyle', fieldsetStyle),
      ('dividerStyle', dividerStyle),
    ]) {
      properties.add(
        DiagnosticsProperty<CivicStyle>(name, style, defaultValue: null),
      );
    }
  }
}

class _CivicScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
  const _CivicScope({required this.data, required super.child});

  final CivicThemeData data;

  @override
  Widget wrap(BuildContext context, Widget child) =>
      _CivicScope(data: data, child: child);

  @override
  bool updateShouldNotify(_CivicScope oldWidget) => data != oldWidget.data;
}

/// Gives a theme to the components below it. [CivicApp] and [CivicHost] already
/// have one; use this for another theme on one part of a page, or in a test.
///
/// ```dart
/// MaterialApp(
///   builder: (context, child) => CivicTheme(
///     data: MediaQuery.platformBrightnessOf(context) == Brightness.dark
///         ? CivicThemeData.dark()
///         : CivicThemeData.light(),
///     child: child!,
///   ),
///   home: const ApplyPage(),
/// )
/// ```
class CivicTheme extends StatelessWidget {
  /// Gives [data] to [child].
  const CivicTheme({super.key, required this.data, required this.child});

  /// The theme.
  final CivicThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  /// The theme for [context], also as `context.civicTheme`. Without one,
  /// Civic's own in light or dark mode, as the system is set.
  static CivicThemeData of(BuildContext context) =>
      maybeOf(context) ??
      switch (MediaQuery.maybePlatformBrightnessOf(context)) {
        Brightness.dark => _darkDefault,
        _ => _lightDefault,
      };

  static final CivicThemeData _lightDefault = CivicThemeData.light();
  static final CivicThemeData _darkDefault = CivicThemeData.dark();

  /// The theme for [context]; null when there is none.
  static CivicThemeData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_CivicScope>()?.data;

  /// The text styles for [context]: those for phones below a window width of
  /// [CivicLayout.medium], else those for wider windows.
  static CivicTextTheme textOf(BuildContext context) {
    final theme = of(context);
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1024;
    return width < CivicLayout.medium ? theme.compactText : theme.text;
  }

  @override
  Widget build(BuildContext context) {
    Widget under = child;
    // The ramp from [data] for the window's width: [textOf] would read the
    // theme above this one, not [data].
    final width = MediaQuery.maybeSizeOf(context)?.width ?? 1024;
    final text = width < CivicLayout.medium ? data.compactText : data.text;
    under = RawTypefaceScope.merge(typefaces: [data.typeface], child: under);
    return _CivicScope(
      data: data,
      child: RawTapTargetScope(
        targets: data.tapTargets,
        child: RawSpacingScope(
          spacing: data.spacing,
          child: DefaultSelectionStyle(
            cursorColor: data.textPrimary,
            selectionColor: data.action.withValues(alpha: 0.28),
            child: ScrollConfiguration(
              behavior: CivicScrollBehavior(data.textSecondary),
              child: IconTheme.merge(
                data: IconThemeData(color: data.textPrimary, size: 24),
                child: DefaultTextStyle(style: text.body, child: under),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CivicThemeData>('data', data));
  }
}

/// A [CivicTheme] that changes to a new [data] with an animation.
///
/// ```dart
/// AnimatedCivicTheme(
///   data: dark ? CivicThemeData.dark() : CivicThemeData.light(),
///   child: page,
/// )
/// ```
class AnimatedCivicTheme extends ImplicitlyAnimatedWidget {
  /// Gives [data] to [child], with an animation when it changes.
  const AnimatedCivicTheme({
    super.key,
    required this.data,
    required this.child,
    super.curve,
    super.duration = const Duration(milliseconds: 200),
    super.onEnd,
  });

  /// The theme.
  final CivicThemeData data;

  /// The widgets that use the theme.
  final Widget child;

  @override
  AnimatedWidgetBaseState<AnimatedCivicTheme> createState() =>
      _AnimatedCivicThemeState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<CivicThemeData>('data', data));
  }
}

class _AnimatedCivicThemeState
    extends AnimatedWidgetBaseState<AnimatedCivicTheme> {
  CivicThemeDataTween? _data;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _data = visitor(
      _data,
      widget.data,
      (value) => CivicThemeDataTween(begin: value as CivicThemeData),
    ) as CivicThemeDataTween?;
  }

  @override
  Widget build(BuildContext context) =>
      CivicTheme(data: _data!.evaluate(animation), child: widget.child);
}

/// Between two themes, for an animation.
class CivicThemeDataTween extends Tween<CivicThemeData> {
  /// From [begin] to [end].
  CivicThemeDataTween({super.begin, super.end});

  @override
  CivicThemeData lerp(double t) => CivicThemeData.lerp(begin!, end!, t);
}

/// Reads the theme from the context.
extension CivicThemeContext on BuildContext {
  /// The theme: `context.civicTheme.action`.
  CivicThemeData get civicTheme => CivicTheme.of(this);

  /// The text styles for this window: `context.civicText.body`.
  CivicTextTheme get civicText => CivicTheme.textOf(this);
}

/// Shows Civic's scroll bar on a computer. [CivicTheme] sets it, so the scroll
/// views of an app have it too.
///
/// ```dart
/// ScrollConfiguration(behavior: CivicScrollBehavior(context.civicTheme.textSecondary), child: ListView(children: const [Text('Permits')]))
/// ```
@immutable
class CivicScrollBehavior extends ScrollBehavior {
  /// A scroll bar in [thumb].
  const CivicScrollBehavior(this.thumb);

  /// The colour of the scroll bar.
  final Color thumb;

  /// The platform of the nearest [CivicHost], else the device's.
  @override
  TargetPlatform getPlatform(BuildContext context) =>
      RawPlatformScope.of(context);

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.macOS ||
    TargetPlatform.windows ||
    TargetPlatform.linux => RawScrollbar(
      controller: details.controller,
      thumbColor: thumb,
      thickness: 8,
      radius: Radius.zero,
      child: child,
    ),
    _ => child,
  };

  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => switch (getPlatform(context)) {
    TargetPlatform.android => StretchingOverscrollIndicator(
      axisDirection: details.direction,
      clipBehavior: details.decorationClipBehavior ?? Clip.hardEdge,
      child: child,
    ),
    _ => child,
  };

  @override
  bool shouldNotify(CivicScrollBehavior oldDelegate) =>
      thumb != oldDelegate.thumb;
}
