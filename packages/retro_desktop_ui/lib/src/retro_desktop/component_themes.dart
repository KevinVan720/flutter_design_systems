import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// The style of a component: Retro Desktop's name for ui_core's [RawStyle]. A property can have a value for each state,
/// such as [WidgetState.hovered] or [WidgetState.disabled].
///
/// A component takes a property from its own `style`, then from the theme's style for it, then from the theme. It uses
/// `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`, `overlayColor`, `side`, `shape`, `borderRadius`,
/// `corners`, `padding`, the sizes, `textStyle`, `alignment`, `mouseCursor`, `depth`, `shadows`, `motion` and the two
/// builders. Where that isn't so, its `style` says it. A shape with a radius above 8 is ignored, and a border is at
/// most 2 wide.
///
/// ```dart
/// RetroDesktopStyle(backgroundColor: WidgetStatePropertyAll(Color(0xFFE0E0E0)))
/// ```
typedef RetroDesktopStyle = RawStyle;

/// The styles of a component, put together for its states; the first one that has a property gives it. Retro Desktop's
/// name for ui_core's [RawStyleOf].
///
/// ```dart
/// RetroDesktopStyleOf([style, theme.buttonTheme], states).fill
/// ```
typedef RetroDesktopStyleOf = RawStyleOf;

/// Puts one style over another.
extension RetroDesktopStyleLayers on RawStyle {
  /// This style over [below]: what this one leaves out comes from [below].
  RawStyle over(RawStyle? below) => RawStyle.layered([this, below]);
}

/// The styles of all components in a theme, for [RetroDesktopThemeData.components]. An empty one changes nothing.
@immutable
class RetroDesktopComponentThemes with Diagnosticable {
  /// The given styles; the others are empty.
  const RetroDesktopComponentThemes({
    this.defaultButton = const RetroDesktopStyle(),
    this.button = const RetroDesktopStyle(),
    this.textButton = const RetroDesktopStyle(),
    this.iconButton = const RetroDesktopStyle(),
    this.checkbox = const RetroDesktopStyle(),
    this.radio = const RetroDesktopStyle(),
    this.switchTheme = const RetroDesktopStyle(),
    this.textField = const RetroDesktopStyle(),
    this.chip = const RetroDesktopStyle(),
    this.slider = const RetroDesktopStyle(),
    this.segmentedButton = const RetroDesktopStyle(),
    this.card = const RetroDesktopStyle(),
    this.dialog = const RetroDesktopStyle(),
    this.sheet = const RetroDesktopStyle(),
    this.menu = const RetroDesktopStyle(),
    this.snackBar = const RetroDesktopStyle(),
    this.tooltip = const RetroDesktopStyle(),
    this.badge = const RetroDesktopStyle(),
    this.avatar = const RetroDesktopStyle(),
    this.option = const RetroDesktopStyle(),
    this.stepper = const RetroDesktopStyle(),
    this.datePicker = const RetroDesktopStyle(),
    this.timePicker = const RetroDesktopStyle(),
    this.appBar = const RetroDesktopStyle(),
    this.navigationBar = const RetroDesktopStyle(),
    this.tabBar = const RetroDesktopStyle(),
    this.listTile = const RetroDesktopStyle(),
    this.disclosure = const RetroDesktopStyle(),
    this.progress = const RetroDesktopStyle(),
    this.notice = const RetroDesktopStyle(),
    this.divider = const RetroDesktopStyle(),
    this.chart = const RetroDesktopStyle(),
    this.toolbar = const RetroDesktopStyle(),
    this.tag = const RetroDesktopStyle(),
    this.breadcrumb = const RetroDesktopStyle(),
    this.table = const RetroDesktopStyle(),
    this.tree = const RetroDesktopStyle(),
    this.timeline = const RetroDesktopStyle(),
    this.calendar = const RetroDesktopStyle(),
    this.popover = const RetroDesktopStyle(),
    this.menuBar = const RetroDesktopStyle(),
    this.scrollTrack = const RetroDesktopStyle(),
    this.scrollThumb = const RetroDesktopStyle(),
    this.scrollArrow = const RetroDesktopStyle(),
    this.status = const RetroDesktopStyle(),
    this.groupBox = const RetroDesktopStyle(),
    this.windowShade = const RetroDesktopStyle(),
    this.rating = const RetroDesktopStyle(),
    this.pagination = const RetroDesktopStyle(),
    this.colorPicker = const RetroDesktopStyle(),
    this.desktop = const RetroDesktopStyle(),
    this.animatedRows = const RetroDesktopStyle(),
    this.arrivingText = const RetroDesktopStyle(),
    this.codeBlock = const RetroDesktopStyle(),
    this.counter = const RetroDesktopStyle(),
    this.followEnd = const RetroDesktopStyle(),
    this.soundBars = const RetroDesktopStyle(),
    this.swap = const RetroDesktopStyle(),
    this.workMark = const RetroDesktopStyle(),
    this.confirm = const RetroDesktopStyle(),
    this.mentions = const RetroDesktopStyle(),
    this.imageViewer = const RetroDesktopStyle(),
    this.board = const RetroDesktopStyle(),
    this.well = const RetroDesktopStyle(),
    this.window = const RetroDesktopStyle(),
  });

  /// The style of every main button ([RetroDesktopButton.isDefaultAction]).
  final RetroDesktopStyle defaultButton;

  /// The style of every grey [RetroDesktopButton].
  final RetroDesktopStyle button;

  /// The style of every [RetroDesktopButton.text].
  final RetroDesktopStyle textButton;

  /// The style of every [RetroDesktopIconButton].
  final RetroDesktopStyle iconButton;

  /// The style of every [RetroDesktopCheckbox].
  final RetroDesktopStyle checkbox;

  /// The style of every [RetroDesktopRadio].
  final RetroDesktopStyle radio;

  /// The style of every [RetroDesktopSwitch].
  final RetroDesktopStyle switchTheme;

  /// The style of every text field, and of what is built on one.
  final RetroDesktopStyle textField;

  /// The style of every [RetroDesktopChip].
  final RetroDesktopStyle chip;

  /// The style of every [RetroDesktopSlider].
  final RetroDesktopStyle slider;

  /// The style of every [RetroDesktopSegmentedButton] and [RetroDesktopChoice].
  final RetroDesktopStyle segmentedButton;

  /// The style of every [RetroDesktopSurface] and [RetroDesktopCard].
  final RetroDesktopStyle card;

  /// The style of every dialog.
  final RetroDesktopStyle dialog;

  /// The style of every bottom sheet.
  final RetroDesktopStyle sheet;

  /// The style of every menu.
  final RetroDesktopStyle menu;

  /// The style of every toast.
  final RetroDesktopStyle snackBar;

  /// The style of every tooltip.
  final RetroDesktopStyle tooltip;

  /// The style of every [RetroDesktopBadge].
  final RetroDesktopStyle badge;

  /// The style of every [RetroDesktopAvatar] and [RetroDesktopMonogram].
  final RetroDesktopStyle avatar;

  /// The style of every [RetroDesktopChoiceBox], and of the options of a [RetroDesktopSelect].
  final RetroDesktopStyle option;

  /// The style of every [RetroDesktopNumberField].
  final RetroDesktopStyle stepper;

  /// The style of every [RetroDesktopDatePicker].
  final RetroDesktopStyle datePicker;

  /// The style of every [RetroDesktopTimePicker].
  final RetroDesktopStyle timePicker;

  /// The style of every [RetroDesktopAppBar].
  final RetroDesktopStyle appBar;

  /// The style of every navigation bar.
  final RetroDesktopStyle navigationBar;

  /// The style of every [RetroDesktopTabBar].
  final RetroDesktopStyle tabBar;

  /// The style of every row, such as [RetroDesktopListTile].
  final RetroDesktopStyle listTile;

  /// The style of every [RetroDesktopDisclosure].
  final RetroDesktopStyle disclosure;

  /// The style of every progress bar, [RetroDesktopMeter], [RetroDesktopStepProgress] and [RetroDesktopSkeleton].
  final RetroDesktopStyle progress;

  /// The style of every [RetroDesktopAlert].
  final RetroDesktopStyle notice;

  /// The style of every [RetroDesktopDivider].
  final RetroDesktopStyle divider;

  /// The style of every chart.
  final RetroDesktopStyle chart;

  /// The style of every [RetroDesktopWindow].
  final RetroDesktopStyle window;

  /// The style of every [RetroDesktopWell].
  final RetroDesktopStyle well;

  /// The style of every [RetroDesktopToolbar] and [RetroDesktopDeskStrip].
  final RetroDesktopStyle toolbar;

  /// The style of every [RetroDesktopTag] and [RetroDesktopFlag].
  final RetroDesktopStyle tag;

  /// The style of every [RetroDesktopBreadcrumb].
  final RetroDesktopStyle breadcrumb;

  /// The style of every [RetroDesktopTable] and [RetroDesktopDataTable].
  final RetroDesktopStyle table;

  /// The style of every [RetroDesktopTreeView].
  final RetroDesktopStyle tree;

  /// The style of every [RetroDesktopTimeline].
  final RetroDesktopStyle timeline;

  /// The style of every [RetroDesktopCalendar] and [RetroDesktopDateRangePicker].
  final RetroDesktopStyle calendar;

  /// The style of every [RetroDesktopPopover].
  final RetroDesktopStyle popover;

  /// The style of every [RetroDesktopMenuBar].
  final RetroDesktopStyle menuBar;

  /// The style of the track in every [RetroDesktopScrollArea].
  final RetroDesktopStyle scrollTrack;

  /// The style of the thumb in every [RetroDesktopScrollArea].
  final RetroDesktopStyle scrollThumb;

  /// The style of the arrow buttons in every [RetroDesktopScrollArea].
  final RetroDesktopStyle scrollArrow;

  /// The style of every empty, loading, success and error state.
  final RetroDesktopStyle status;

  /// The style of every [RetroDesktopGroupBox].
  final RetroDesktopStyle groupBox;

  /// The style of every [RetroDesktopWindowShade].
  final RetroDesktopStyle windowShade;

  /// The style of every [RetroDesktopRating].
  final RetroDesktopStyle rating;

  /// The style of every [RetroDesktopPagination].
  final RetroDesktopStyle pagination;

  /// The style of every [RetroDesktopColorPicker].
  final RetroDesktopStyle colorPicker;

  /// The style of the desktop behind the windows.
  final RetroDesktopStyle desktop;

  /// The style of every [RetroDesktopAnimatedRows].
  final RetroDesktopStyle animatedRows;

  /// The style of every [RetroDesktopArrivingText].
  final RetroDesktopStyle arrivingText;

  /// The style of every [RetroDesktopCodeBlock].
  final RetroDesktopStyle codeBlock;

  /// The style of every [RetroDesktopCounter].
  final RetroDesktopStyle counter;

  /// The style of every [RetroDesktopFollowEnd].
  final RetroDesktopStyle followEnd;

  /// The style of every [RetroDesktopSoundBars].
  final RetroDesktopStyle soundBars;

  /// The style of every [RetroDesktopSwap].
  final RetroDesktopStyle swap;

  /// The style of every [RetroDesktopWorkMark].
  final RetroDesktopStyle workMark;

  /// The style of every [RetroDesktopSlideToConfirm] and [RetroDesktopHoldToConfirm].
  final RetroDesktopStyle confirm;

  /// The style of the list of every [RetroDesktopMentions], over [menu].
  final RetroDesktopStyle mentions;

  /// The style of every image viewer.
  final RetroDesktopStyle imageViewer;

  /// The style of the cards on every [RetroDesktopBoard], over [card].
  final RetroDesktopStyle board;

  static const List<String> _names = [
    'defaultButton',
    'button',
    'textButton',
    'iconButton',
    'checkbox',
    'radio',
    'switchTheme',
    'textField',
    'chip',
    'slider',
    'segmentedButton',
    'card',
    'dialog',
    'sheet',
    'menu',
    'snackBar',
    'tooltip',
    'badge',
    'avatar',
    'option',
    'stepper',
    'datePicker',
    'timePicker',
    'appBar',
    'navigationBar',
    'tabBar',
    'listTile',
    'disclosure',
    'progress',
    'notice',
    'divider',
    'chart',
    'toolbar',
    'well',
    'window',
    'tag',
    'breadcrumb',
    'table',
    'tree',
    'timeline',
    'calendar',
    'popover',
    'menuBar',
    'scrollTrack',
    'scrollThumb',
    'scrollArrow',
    'status',
    'groupBox',
    'windowShade',
    'rating',
    'pagination',
    'colorPicker',
    'desktop',
    'animatedRows',
    'arrivingText',
    'codeBlock',
    'counter',
    'followEnd',
    'soundBars',
    'swap',
    'workMark',
    'confirm',
    'mentions',
    'imageViewer',
    'board',
  ];

  List<RetroDesktopStyle> get _all => [
    defaultButton,
    button,
    textButton,
    iconButton,
    checkbox,
    radio,
    switchTheme,
    textField,
    chip,
    slider,
    segmentedButton,
    card,
    dialog,
    sheet,
    menu,
    snackBar,
    tooltip,
    badge,
    avatar,
    option,
    stepper,
    datePicker,
    timePicker,
    appBar,
    navigationBar,
    tabBar,
    listTile,
    disclosure,
    progress,
    notice,
    divider,
    chart,
    toolbar,
    well,
    window,
    tag,
    breadcrumb,
    table,
    tree,
    timeline,
    calendar,
    popover,
    menuBar,
    scrollTrack,
    scrollThumb,
    scrollArrow,
    status,
    groupBox,
    windowShade,
    rating,
    pagination,
    colorPicker,
    desktop,
    animatedRows,
    arrivingText,
    codeBlock,
    counter,
    followEnd,
    soundBars,
    swap,
    workMark,
    confirm,
    mentions,
    imageViewer,
    board,
  ];

  static RetroDesktopComponentThemes _of(List<RetroDesktopStyle> s) =>
      RetroDesktopComponentThemes(
        defaultButton: s[0],
        button: s[1],
        textButton: s[2],
        iconButton: s[3],
        checkbox: s[4],
        radio: s[5],
        switchTheme: s[6],
        textField: s[7],
        chip: s[8],
        slider: s[9],
        segmentedButton: s[10],
        card: s[11],
        dialog: s[12],
        sheet: s[13],
        menu: s[14],
        snackBar: s[15],
        tooltip: s[16],
        badge: s[17],
        avatar: s[18],
        option: s[19],
        stepper: s[20],
        datePicker: s[21],
        timePicker: s[22],
        appBar: s[23],
        navigationBar: s[24],
        tabBar: s[25],
        listTile: s[26],
        disclosure: s[27],
        progress: s[28],
        notice: s[29],
        divider: s[30],
        chart: s[31],
        window: s[34],
        well: s[33],
        toolbar: s[32],
        tag: s[35],
        breadcrumb: s[36],
        table: s[37],
        tree: s[38],
        timeline: s[39],
        calendar: s[40],
        popover: s[41],
        menuBar: s[42],
        scrollTrack: s[43],
        scrollThumb: s[44],
        scrollArrow: s[45],
        status: s[46],
        groupBox: s[47],
        windowShade: s[48],
        rating: s[49],
        pagination: s[50],
        colorPicker: s[51],
        desktop: s[52],
        animatedRows: s[53],
        arrivingText: s[54],
        codeBlock: s[55],
        counter: s[56],
        followEnd: s[57],
        soundBars: s[58],
        swap: s[59],
        workMark: s[60],
        confirm: s[61],
        mentions: s[62],
        imageViewer: s[63],
        board: s[64],
      );

  /// A copy with the given styles replaced.
  RetroDesktopComponentThemes copyWith({
    RetroDesktopStyle? defaultButton,
    RetroDesktopStyle? button,
    RetroDesktopStyle? textButton,
    RetroDesktopStyle? iconButton,
    RetroDesktopStyle? checkbox,
    RetroDesktopStyle? radio,
    RetroDesktopStyle? switchTheme,
    RetroDesktopStyle? textField,
    RetroDesktopStyle? chip,
    RetroDesktopStyle? slider,
    RetroDesktopStyle? segmentedButton,
    RetroDesktopStyle? card,
    RetroDesktopStyle? dialog,
    RetroDesktopStyle? sheet,
    RetroDesktopStyle? menu,
    RetroDesktopStyle? snackBar,
    RetroDesktopStyle? tooltip,
    RetroDesktopStyle? badge,
    RetroDesktopStyle? avatar,
    RetroDesktopStyle? option,
    RetroDesktopStyle? stepper,
    RetroDesktopStyle? datePicker,
    RetroDesktopStyle? timePicker,
    RetroDesktopStyle? appBar,
    RetroDesktopStyle? navigationBar,
    RetroDesktopStyle? tabBar,
    RetroDesktopStyle? listTile,
    RetroDesktopStyle? disclosure,
    RetroDesktopStyle? progress,
    RetroDesktopStyle? notice,
    RetroDesktopStyle? divider,
    RetroDesktopStyle? chart,
    RetroDesktopStyle? toolbar,
    RetroDesktopStyle? well,
    RetroDesktopStyle? window,
    RetroDesktopStyle? tag,
    RetroDesktopStyle? breadcrumb,
    RetroDesktopStyle? table,
    RetroDesktopStyle? tree,
    RetroDesktopStyle? timeline,
    RetroDesktopStyle? calendar,
    RetroDesktopStyle? popover,
    RetroDesktopStyle? menuBar,
    RetroDesktopStyle? scrollTrack,
    RetroDesktopStyle? scrollThumb,
    RetroDesktopStyle? scrollArrow,
    RetroDesktopStyle? status,
    RetroDesktopStyle? groupBox,
    RetroDesktopStyle? windowShade,
    RetroDesktopStyle? rating,
    RetroDesktopStyle? pagination,
    RetroDesktopStyle? colorPicker,
    RetroDesktopStyle? desktop,
    RetroDesktopStyle? animatedRows,
    RetroDesktopStyle? arrivingText,
    RetroDesktopStyle? codeBlock,
    RetroDesktopStyle? counter,
    RetroDesktopStyle? followEnd,
    RetroDesktopStyle? soundBars,
    RetroDesktopStyle? swap,
    RetroDesktopStyle? workMark,
    RetroDesktopStyle? confirm,
    RetroDesktopStyle? mentions,
    RetroDesktopStyle? imageViewer,
    RetroDesktopStyle? board,
  }) => RetroDesktopComponentThemes(
    defaultButton: defaultButton ?? this.defaultButton,
    button: button ?? this.button,
    textButton: textButton ?? this.textButton,
    iconButton: iconButton ?? this.iconButton,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    textField: textField ?? this.textField,
    chip: chip ?? this.chip,
    slider: slider ?? this.slider,
    segmentedButton: segmentedButton ?? this.segmentedButton,
    card: card ?? this.card,
    dialog: dialog ?? this.dialog,
    sheet: sheet ?? this.sheet,
    menu: menu ?? this.menu,
    snackBar: snackBar ?? this.snackBar,
    tooltip: tooltip ?? this.tooltip,
    badge: badge ?? this.badge,
    avatar: avatar ?? this.avatar,
    option: option ?? this.option,
    stepper: stepper ?? this.stepper,
    datePicker: datePicker ?? this.datePicker,
    timePicker: timePicker ?? this.timePicker,
    appBar: appBar ?? this.appBar,
    navigationBar: navigationBar ?? this.navigationBar,
    tabBar: tabBar ?? this.tabBar,
    listTile: listTile ?? this.listTile,
    disclosure: disclosure ?? this.disclosure,
    progress: progress ?? this.progress,
    notice: notice ?? this.notice,
    divider: divider ?? this.divider,
    chart: chart ?? this.chart,
    toolbar: toolbar ?? this.toolbar,
    well: well ?? this.well,
    window: window ?? this.window,
    tag: tag ?? this.tag,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    table: table ?? this.table,
    tree: tree ?? this.tree,
    timeline: timeline ?? this.timeline,
    calendar: calendar ?? this.calendar,
    popover: popover ?? this.popover,
    menuBar: menuBar ?? this.menuBar,
    scrollTrack: scrollTrack ?? this.scrollTrack,
    scrollThumb: scrollThumb ?? this.scrollThumb,
    scrollArrow: scrollArrow ?? this.scrollArrow,
    status: status ?? this.status,
    groupBox: groupBox ?? this.groupBox,
    windowShade: windowShade ?? this.windowShade,
    rating: rating ?? this.rating,
    pagination: pagination ?? this.pagination,
    colorPicker: colorPicker ?? this.colorPicker,
    desktop: desktop ?? this.desktop,
    animatedRows: animatedRows ?? this.animatedRows,
    arrivingText: arrivingText ?? this.arrivingText,
    codeBlock: codeBlock ?? this.codeBlock,
    counter: counter ?? this.counter,
    followEnd: followEnd ?? this.followEnd,
    soundBars: soundBars ?? this.soundBars,
    swap: swap ?? this.swap,
    workMark: workMark ?? this.workMark,
    confirm: confirm ?? this.confirm,
    mentions: mentions ?? this.mentions,
    imageViewer: imageViewer ?? this.imageViewer,
    board: board ?? this.board,
  );

  /// Between [a] and [b] at [t].
  static RetroDesktopComponentThemes lerp(
    RetroDesktopComponentThemes a,
    RetroDesktopComponentThemes b,
    double t,
  ) {
    if (identical(a, b)) return a;
    final x = a._all, y = b._all;
    return _of([
      for (var i = 0; i < x.length; i++) RetroDesktopStyle.lerp(x[i], y[i], t)!,
    ]);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RetroDesktopComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < _names.length; i++) {
      properties.add(
        DiagnosticsProperty<RetroDesktopStyle>(
          _names[i],
          all[i],
          defaultValue: const RetroDesktopStyle(),
        ),
      );
    }
  }
}

/// The states of a control, for its style.
Set<WidgetState> retroDesktopStates({
  bool enabled = true,
  bool hovered = false,
  bool focused = false,
  bool pressed = false,
  bool selected = false,
  bool error = false,
}) => {
  if (!enabled) WidgetState.disabled,
  if (hovered) WidgetState.hovered,
  if (focused) WidgetState.focused,
  if (pressed) WidgetState.pressed,
  if (selected) WidgetState.selected,
  if (error) WidgetState.error,
};
