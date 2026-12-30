// The per-part style, as Material's ButtonStyle has it, and the component
// themes that carry one per part. Every slot is a WidgetStateProperty and
// null means "the look's own", so a theme that sets none draws Frosted as
// it was designed.

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawStyle, RawStyleOf;

/// The style of a component, as Material's `ButtonStyle`: colours, sizes, shape and text style, each with a value for
/// every state. What is null comes from the theme.
///
/// Set it for the whole app in [FrostedComponentThemes], or for one widget with its `style`, which comes first.
///
/// A component uses `backgroundColor`, `foregroundColor`, `iconColor`, `sideColor`, `side`, `shape`, `borderRadius`,
/// `corners`, `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`. Its
/// own `style` tells what it uses besides these, or doesn't use.
///
/// ```dart
/// FrostedButton(
///   onPressed: save,
///   style: FrostedStyle(
///     backgroundColor: WidgetStatePropertyAll(Color(0xFF1F6FEB)),
///     shape: WidgetStatePropertyAll(StadiumBorder()),
///   ),
///   child: Text('Save'),
/// )
/// ```
typedef FrostedStyle = RawStyle;

/// The styles of a component in its present states, with the most important one first.
typedef FrostedStyleOf = RawStyleOf;

/// The style of each kind of component for the whole app, as Material's component themes. Set it with
/// `FrostedThemeData.components`. The `style` of a widget comes before it.
///
/// ```dart
/// final theme = FrostedThemeData.opal().copyWith(
///   components: const FrostedComponentThemes(
///     card: FrostedStyle(padding: WidgetStatePropertyAll(EdgeInsets.all(24))),
///   ),
/// );
/// ```
@immutable
class FrostedComponentThemes with Diagnosticable {
  /// Styles by their names. Those you don't give are empty.
  const FrostedComponentThemes({
    this.button = const FrostedStyle(),
    this.iconButton = const FrostedStyle(),
    this.textField = const FrostedStyle(),
    this.checkbox = const FrostedStyle(),
    this.radio = const FrostedStyle(),
    this.switchTheme = const FrostedStyle(),
    this.slider = const FrostedStyle(),
    this.chip = const FrostedStyle(),
    this.segmentedButton = const FrostedStyle(),
    this.tabBar = const FrostedStyle(),
    this.listTile = const FrostedStyle(),
    this.card = const FrostedStyle(),
    this.dialog = const FrostedStyle(),
    this.sheet = const FrostedStyle(),
    this.menu = const FrostedStyle(),
    this.snackBar = const FrostedStyle(),
    this.tooltip = const FrostedStyle(),
    this.navigationBar = const FrostedStyle(),
    this.badge = const FrostedStyle(),
    this.avatar = const FrostedStyle(),
    this.option = const FrostedStyle(),
    this.numberField = const FrostedStyle(),
    this.datePicker = const FrostedStyle(),
    this.timePicker = const FrostedStyle(),
    this.appBar = const FrostedStyle(),
    this.navigationDrawer = const FrostedStyle(),
    this.navigationRail = const FrostedStyle(),
    this.popover = const FrostedStyle(),
    this.hoverCard = const FrostedStyle(),
    this.menuBar = const FrostedStyle(),
    this.contextMenu = const FrostedStyle(),
    this.command = const FrostedStyle(),
    this.splitButton = const FrostedStyle(),
    this.toggleGroup = const FrostedStyle(),
    this.buttonGroup = const FrostedStyle(),
    this.kbd = const FrostedStyle(),
    this.link = const FrostedStyle(),
    this.banner = const FrostedStyle(),
    this.note = const FrostedStyle(),
    this.sectionHeader = const FrostedStyle(),
    this.keyValue = const FrostedStyle(),
    this.listSection = const FrostedStyle(),
    this.row = const FrostedStyle(),
    this.divider = const FrostedStyle(),
    this.disclosure = const FrostedStyle(),
    this.timeline = const FrostedStyle(),
    this.table = const FrostedStyle(),
    this.tree = const FrostedStyle(),
    this.breadcrumb = const FrostedStyle(),
    this.pagination = const FrostedStyle(),
    this.stepProgress = const FrostedStyle(),
    this.pageDots = const FrostedStyle(),
    this.calendar = const FrostedStyle(),
    this.progress = const FrostedStyle(),
    this.skeleton = const FrostedStyle(),
    this.animatedRows = const FrostedStyle(),
    this.arrivingText = const FrostedStyle(),
    this.codeBlock = const FrostedStyle(),
    this.followEnd = const FrostedStyle(),
    this.soundBars = const FrostedStyle(),
    this.swap = const FrostedStyle(),
    this.workMark = const FrostedStyle(),
    this.confirm = const FrostedStyle(),
    this.mentions = const FrostedStyle(),
    this.imageViewer = const FrostedStyle(),
    this.board = const FrostedStyle(),
    this.rating = const FrostedStyle(),
    this.fileUpload = const FrostedStyle(),
    this.statusView = const FrostedStyle(),
    this.mark = const FrostedStyle(),
    this.tag = const FrostedStyle(),
    this.meter = const FrostedStyle(),
    this.charts = const FrostedStyle(),
    this.walletCard = const FrostedStyle(),
    this.goal = const FrostedStyle(),
    this.pane = const FrostedStyle(),
    this.form = const FrostedStyle(),
    this.signIn = const FrostedStyle(),
    this.composer = const FrostedStyle(),
    this.colorPicker = const FrostedStyle(),
    this.swipeActions = const FrostedStyle(),
    this.actionBar = const FrostedStyle(),
    this.carousel = const FrostedStyle(),
    this.scrollArea = const FrostedStyle(),
    this.header = const FrostedStyle(),
    this.media = const FrostedStyle(),
    this.avatarGroup = const FrostedStyle(),
    this.actionTiles = const FrostedStyle(),
    this.choiceGroup = const FrostedStyle(),
    this.scaffold = const FrostedStyle(),
    this.surface = const FrostedStyle(),
    this.actionSheet = const FrostedStyle(),
    this.combobox = const FrostedStyle(),
    this.wheelPicker = const FrostedStyle(),
    this.menuList = const FrostedStyle(),
    this.money = const FrostedStyle(),
  });

  /// The style of [FrostedButton], in all its variants.
  final FrostedStyle button;

  /// The style of [FrostedIconButton].
  final FrostedStyle iconButton;

  /// The style of text fields and of the fields that open something: [FrostedTextField], [FrostedTextArea],
  /// [FrostedPasswordField], [FrostedAmountField], [FrostedNumberField], [FrostedSelect], [FrostedDateField] and
  /// [FrostedDateTimePicker].
  final FrostedStyle textField;

  /// The style of [FrostedCheckbox], also in a [FrostedCheckRow] and a [FrostedCheckboxGroup].
  final FrostedStyle checkbox;

  /// The style of [FrostedRadio].
  final FrostedStyle radio;

  /// The style of [FrostedSwitch]: `backgroundColor` is its track and `foregroundColor` its knob.
  final FrostedStyle switchTheme;

  /// The style of [FrostedSlider] and [FrostedRangeSlider]: `backgroundColor` is the track up to the value and
  /// `foregroundColor` the knob.
  final FrostedStyle slider;

  /// The style of [FrostedChip].
  final FrostedStyle chip;

  /// The style of [FrostedSegmentedButton]: `side` and `shape` are those of its track, `backgroundColor` and
  /// `foregroundColor` those of the selected segment.
  final FrostedStyle segmentedButton;

  /// The style of [FrostedTabBar].
  final FrostedStyle tabBar;

  /// The style of [FrostedListTile].
  final FrostedStyle listTile;

  /// The style of [FrostedCard].
  final FrostedStyle card;

  /// The style of [FrostedDialog].
  final FrostedStyle dialog;

  /// The style of [FrostedBottomSheet] and the other sheets.
  final FrostedStyle sheet;

  /// The style of [FrostedMenu], and of the panel of other lists that open.
  final FrostedStyle menu;

  /// The style of [FrostedSnackBar].
  final FrostedStyle snackBar;

  /// The style of [FrostedTooltip].
  final FrostedStyle tooltip;

  /// The style of [FrostedNavigationBar].
  final FrostedStyle navigationBar;

  /// The style of [FrostedBadge].
  final FrostedStyle badge;

  /// The style of [FrostedAvatar].
  final FrostedStyle avatar;

  /// The style of [FrostedOption].
  final FrostedStyle option;

  /// The style of the two buttons of a [FrostedNumberField].
  final FrostedStyle numberField;

  /// The style of [FrostedDatePicker].
  final FrostedStyle datePicker;

  /// The style of [FrostedTimePicker].
  final FrostedStyle timePicker;

  /// The style of [FrostedAppBar] and of what is in it: [FrostedBack], [FrostedNavAction], [FrostedBell] and
  /// [FrostedAccountMarks].
  final FrostedStyle appBar;

  /// The style of [FrostedNavigationDrawer] and [FrostedSidebarAction].
  final FrostedStyle navigationDrawer;

  /// The style of [FrostedNavigationRail].
  final FrostedStyle navigationRail;

  /// The style of [FrostedPopover].
  final FrostedStyle popover;

  /// The style of [FrostedHoverCard].
  final FrostedStyle hoverCard;

  /// The style of [FrostedMenuBar].
  final FrostedStyle menuBar;

  /// The style of [FrostedContextMenu].
  final FrostedStyle contextMenu;

  /// The style of [FrostedCommand].
  final FrostedStyle command;

  /// The style of [FrostedSplitButton].
  final FrostedStyle splitButton;

  /// The style of [FrostedToggleGroup].
  final FrostedStyle toggleGroup;

  /// The style of [FrostedButtonGroup] and [FrostedButtonRow].
  final FrostedStyle buttonGroup;

  /// The style of [FrostedKbd].
  final FrostedStyle kbd;

  /// The style of [FrostedLink].
  final FrostedStyle link;

  /// The style of [FrostedBanner].
  final FrostedStyle banner;

  /// The style of [FrostedNote], [FrostedNoteHero], [FrostedNudge] and [FrostedSuggestion].
  final FrostedStyle note;

  /// The style of [FrostedSectionHeader], [FrostedCardHeader] and [FrostedMonthDivider].
  final FrostedStyle sectionHeader;

  /// The style of [FrostedKeyValue] and [FrostedDescriptionList].
  final FrostedStyle keyValue;

  /// The style of [FrostedListSection], [FrostedRowGroup] and [FrostedReorderableListView].
  final FrostedStyle listSection;

  /// The style of [FrostedPickerRow], [FrostedCheckRow], [FrostedRowEnd] and [FrostedSearchLink].
  final FrostedStyle row;

  /// The style of [FrostedDivider].
  final FrostedStyle divider;

  /// The style of [FrostedDisclosure].
  final FrostedStyle disclosure;

  /// The style of [FrostedTimeline].
  final FrostedStyle timeline;

  /// The style of [FrostedDataTable] and [FrostedTable].
  final FrostedStyle table;

  /// The style of [FrostedTreeView].
  final FrostedStyle tree;

  /// The style of [FrostedBreadcrumb].
  final FrostedStyle breadcrumb;

  /// The style of [FrostedPagination].
  final FrostedStyle pagination;

  /// The style of [FrostedStepProgress].
  final FrostedStyle stepProgress;

  /// The style of [FrostedPageDots].
  final FrostedStyle pageDots;

  /// The style of [FrostedCalendar], [FrostedDateRangePicker] and [FrostedWeekStrip].
  final FrostedStyle calendar;

  /// The style of [FrostedLinearProgressIndicator], [FrostedCircularProgressIndicator] and [FrostedRefreshIndicator].
  final FrostedStyle progress;

  /// The style of [FrostedSkeleton].
  final FrostedStyle skeleton;

  /// The style of [FrostedAnimatedRows].
  final FrostedStyle animatedRows;

  /// The style of [FrostedArrivingText].
  final FrostedStyle arrivingText;

  /// The style of [FrostedCodeBlock].
  final FrostedStyle codeBlock;

  /// The style of [FrostedFollowEnd].
  final FrostedStyle followEnd;

  /// The style of [FrostedSoundBars].
  final FrostedStyle soundBars;

  /// The style of [FrostedSwap].
  final FrostedStyle swap;

  /// The style of [FrostedWorkMark].
  final FrostedStyle workMark;

  /// The style of [FrostedSlideToConfirm] and [FrostedHoldToConfirm].
  final FrostedStyle confirm;

  /// The style of the list of a [FrostedMentions].
  final FrostedStyle mentions;

  /// The style of the buttons of [showFrostedImageViewer].
  final FrostedStyle imageViewer;

  /// The style of the cards of a [FrostedBoard].
  final FrostedStyle board;

  /// The style of [FrostedRating].
  final FrostedStyle rating;

  /// The style of [FrostedFileUpload].
  final FrostedStyle fileUpload;

  /// The style of [FrostedStatusView], [FrostedLoadingState], [FrostedErrorState] and [FrostedEmptyState].
  final FrostedStyle statusView;

  /// The style of small marks: [FrostedMonogram], [FrostedIconMark], [FrostedDateBlock], [FrostedSwatch],
  /// [FrostedDoneMark], [FrostedHueDot], [FrostedBadgeDot] and [FrostedWordmark].
  final FrostedStyle mark;

  /// The style of [FrostedTag].
  final FrostedStyle tag;

  /// The style of [FrostedMeter], [FrostedBar] and the other meters.
  final FrostedStyle meter;

  /// The style of the charts and of their [FrostedLegend].
  final FrostedStyle charts;

  /// The style of a bank card. No component of the package uses it.
  final FrostedStyle walletCard;

  /// The style of a card for a goal. No component of the package uses it.
  final FrostedStyle goal;

  /// The style of [FrostedPane].
  final FrostedStyle pane;

  /// The style of forms: [FrostedFormSection], [FrostedFormRow], [FrostedFormField], [FrostedInputGroup],
  /// [FrostedSettingsGroup] and the rows for settings.
  final FrostedStyle form;

  /// The style of a button to sign in. No component of the package uses it.
  final FrostedStyle signIn;

  /// The style of [FrostedComposer].
  final FrostedStyle composer;

  /// The style of [FrostedColorPicker].
  final FrostedStyle colorPicker;

  /// The style of [FrostedSwipeActions].
  final FrostedStyle swipeActions;

  /// The style of [FrostedActionBar].
  final FrostedStyle actionBar;

  /// The style of [FrostedCarouselView].
  final FrostedStyle carousel;

  /// The style of [FrostedScrollArea] and [FrostedResizable].
  final FrostedStyle scrollArea;

  /// The style of [FrostedProfileHero].
  final FrostedStyle header;

  /// The style of [FrostedMedia] and [FrostedThumbnail].
  final FrostedStyle media;

  /// The style of [FrostedAvatarGroup].
  final FrostedStyle avatarGroup;

  /// The style of [FrostedQuickActions].
  final FrostedStyle actionTiles;

  /// The style of groups of options: [FrostedRadioGroup], [FrostedChoices], [FrostedFilterChipGroup] and
  /// [FrostedIconPicker].
  final FrostedStyle choiceGroup;

  /// The style of [FrostedScaffold].
  final FrostedStyle scaffold;

  /// The style of [FrostedSurface].
  final FrostedStyle surface;

  /// The style of [FrostedActionSheet].
  final FrostedStyle actionSheet;

  /// The style of [FrostedCombobox] and [FrostedMultiSelect].
  final FrostedStyle combobox;

  /// The style of [FrostedWheelPicker].
  final FrostedStyle wheelPicker;

  /// The style of a [FrostedMenu] that is part of a page.
  final FrostedStyle menuList;

  /// The style of [FrostedMoney], [FrostedPercent], [FrostedFigure], [FrostedStats] and [FrostedCounter].
  final FrostedStyle money;

  static const List<String> _names = [
    'button',
    'iconButton',
    'textField',
    'checkbox',
    'radio',
    'switchTheme',
    'slider',
    'chip',
    'segmentedButton',
    'tabBar',
    'listTile',
    'card',
    'dialog',
    'sheet',
    'menu',
    'snackBar',
    'tooltip',
    'navigationBar',
    'badge',
    'avatar',
    'option',
    'numberField',
    'datePicker',
    'timePicker',
    'appBar',
    'navigationDrawer',
    'navigationRail',
    'popover',
    'hoverCard',
    'menuBar',
    'contextMenu',
    'command',
    'splitButton',
    'toggleGroup',
    'buttonGroup',
    'kbd',
    'link',
    'banner',
    'note',
    'sectionHeader',
    'keyValue',
    'listSection',
    'row',
    'divider',
    'disclosure',
    'timeline',
    'table',
    'tree',
    'breadcrumb',
    'pagination',
    'stepProgress',
    'pageDots',
    'calendar',
    'progress',
    'skeleton',
    'animatedRows',
    'arrivingText',
    'codeBlock',
    'followEnd',
    'soundBars',
    'swap',
    'workMark',
    'confirm',
    'mentions',
    'imageViewer',
    'board',
    'rating',
    'fileUpload',
    'statusView',
    'mark',
    'tag',
    'meter',
    'charts',
    'walletCard',
    'goal',
    'pane',
    'form',
    'signIn',
    'composer',
    'colorPicker',
    'swipeActions',
    'actionBar',
    'carousel',
    'scrollArea',
    'header',
    'media',
    'avatarGroup',
    'actionTiles',
    'choiceGroup',
    'scaffold',
    'surface',
    'actionSheet',
    'combobox',
    'wheelPicker',
    'menuList',
    'money',
  ];

  List<FrostedStyle> get _all => [
    button,
    iconButton,
    textField,
    checkbox,
    radio,
    switchTheme,
    slider,
    chip,
    segmentedButton,
    tabBar,
    listTile,
    card,
    dialog,
    sheet,
    menu,
    snackBar,
    tooltip,
    navigationBar,
    badge,
    avatar,
    option,
    numberField,
    datePicker,
    timePicker,
    appBar,
    navigationDrawer,
    navigationRail,
    popover,
    hoverCard,
    menuBar,
    contextMenu,
    command,
    splitButton,
    toggleGroup,
    buttonGroup,
    kbd,
    link,
    banner,
    note,
    sectionHeader,
    keyValue,
    listSection,
    row,
    divider,
    disclosure,
    timeline,
    table,
    tree,
    breadcrumb,
    pagination,
    stepProgress,
    pageDots,
    calendar,
    progress,
    skeleton,
    animatedRows,
    arrivingText,
    codeBlock,
    followEnd,
    soundBars,
    swap,
    workMark,
    confirm,
    mentions,
    imageViewer,
    board,
    rating,
    fileUpload,
    statusView,
    mark,
    tag,
    meter,
    charts,
    walletCard,
    goal,
    pane,
    form,
    signIn,
    composer,
    colorPicker,
    swipeActions,
    actionBar,
    carousel,
    scrollArea,
    header,
    media,
    avatarGroup,
    actionTiles,
    choiceGroup,
    scaffold,
    surface,
    actionSheet,
    combobox,
    wheelPicker,
    menuList,
    money,
  ];

  /// A copy with the given styles.
  FrostedComponentThemes copyWith({
    FrostedStyle? button,
    FrostedStyle? iconButton,
    FrostedStyle? textField,
    FrostedStyle? checkbox,
    FrostedStyle? radio,
    FrostedStyle? switchTheme,
    FrostedStyle? slider,
    FrostedStyle? chip,
    FrostedStyle? segmentedButton,
    FrostedStyle? tabBar,
    FrostedStyle? listTile,
    FrostedStyle? card,
    FrostedStyle? dialog,
    FrostedStyle? sheet,
    FrostedStyle? menu,
    FrostedStyle? snackBar,
    FrostedStyle? tooltip,
    FrostedStyle? navigationBar,
    FrostedStyle? badge,
    FrostedStyle? avatar,
    FrostedStyle? option,
    FrostedStyle? numberField,
    FrostedStyle? datePicker,
    FrostedStyle? timePicker,
    FrostedStyle? appBar,
    FrostedStyle? navigationDrawer,
    FrostedStyle? navigationRail,
    FrostedStyle? popover,
    FrostedStyle? hoverCard,
    FrostedStyle? menuBar,
    FrostedStyle? contextMenu,
    FrostedStyle? command,
    FrostedStyle? splitButton,
    FrostedStyle? toggleGroup,
    FrostedStyle? buttonGroup,
    FrostedStyle? kbd,
    FrostedStyle? link,
    FrostedStyle? banner,
    FrostedStyle? note,
    FrostedStyle? sectionHeader,
    FrostedStyle? keyValue,
    FrostedStyle? listSection,
    FrostedStyle? row,
    FrostedStyle? divider,
    FrostedStyle? disclosure,
    FrostedStyle? timeline,
    FrostedStyle? table,
    FrostedStyle? tree,
    FrostedStyle? breadcrumb,
    FrostedStyle? pagination,
    FrostedStyle? stepProgress,
    FrostedStyle? pageDots,
    FrostedStyle? calendar,
    FrostedStyle? progress,
    FrostedStyle? skeleton,
    FrostedStyle? animatedRows,
    FrostedStyle? arrivingText,
    FrostedStyle? codeBlock,
    FrostedStyle? followEnd,
    FrostedStyle? soundBars,
    FrostedStyle? swap,
    FrostedStyle? workMark,
    FrostedStyle? confirm,
    FrostedStyle? mentions,
    FrostedStyle? imageViewer,
    FrostedStyle? board,
    FrostedStyle? rating,
    FrostedStyle? fileUpload,
    FrostedStyle? statusView,
    FrostedStyle? mark,
    FrostedStyle? tag,
    FrostedStyle? meter,
    FrostedStyle? charts,
    FrostedStyle? walletCard,
    FrostedStyle? goal,
    FrostedStyle? pane,
    FrostedStyle? form,
    FrostedStyle? signIn,
    FrostedStyle? composer,
    FrostedStyle? colorPicker,
    FrostedStyle? swipeActions,
    FrostedStyle? actionBar,
    FrostedStyle? carousel,
    FrostedStyle? scrollArea,
    FrostedStyle? header,
    FrostedStyle? media,
    FrostedStyle? avatarGroup,
    FrostedStyle? actionTiles,
    FrostedStyle? choiceGroup,
    FrostedStyle? scaffold,
    FrostedStyle? surface,
    FrostedStyle? actionSheet,
    FrostedStyle? combobox,
    FrostedStyle? wheelPicker,
    FrostedStyle? menuList,
    FrostedStyle? money,
  }) => FrostedComponentThemes(
    button: button ?? this.button,
    iconButton: iconButton ?? this.iconButton,
    textField: textField ?? this.textField,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    slider: slider ?? this.slider,
    chip: chip ?? this.chip,
    segmentedButton: segmentedButton ?? this.segmentedButton,
    tabBar: tabBar ?? this.tabBar,
    listTile: listTile ?? this.listTile,
    card: card ?? this.card,
    dialog: dialog ?? this.dialog,
    sheet: sheet ?? this.sheet,
    menu: menu ?? this.menu,
    snackBar: snackBar ?? this.snackBar,
    tooltip: tooltip ?? this.tooltip,
    navigationBar: navigationBar ?? this.navigationBar,
    badge: badge ?? this.badge,
    avatar: avatar ?? this.avatar,
    option: option ?? this.option,
    numberField: numberField ?? this.numberField,
    datePicker: datePicker ?? this.datePicker,
    timePicker: timePicker ?? this.timePicker,
    appBar: appBar ?? this.appBar,
    navigationDrawer: navigationDrawer ?? this.navigationDrawer,
    navigationRail: navigationRail ?? this.navigationRail,
    popover: popover ?? this.popover,
    hoverCard: hoverCard ?? this.hoverCard,
    menuBar: menuBar ?? this.menuBar,
    contextMenu: contextMenu ?? this.contextMenu,
    command: command ?? this.command,
    splitButton: splitButton ?? this.splitButton,
    toggleGroup: toggleGroup ?? this.toggleGroup,
    buttonGroup: buttonGroup ?? this.buttonGroup,
    kbd: kbd ?? this.kbd,
    link: link ?? this.link,
    banner: banner ?? this.banner,
    note: note ?? this.note,
    sectionHeader: sectionHeader ?? this.sectionHeader,
    keyValue: keyValue ?? this.keyValue,
    listSection: listSection ?? this.listSection,
    row: row ?? this.row,
    divider: divider ?? this.divider,
    disclosure: disclosure ?? this.disclosure,
    timeline: timeline ?? this.timeline,
    table: table ?? this.table,
    tree: tree ?? this.tree,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    pagination: pagination ?? this.pagination,
    stepProgress: stepProgress ?? this.stepProgress,
    pageDots: pageDots ?? this.pageDots,
    calendar: calendar ?? this.calendar,
    progress: progress ?? this.progress,
    skeleton: skeleton ?? this.skeleton,
    animatedRows: animatedRows ?? this.animatedRows,
    arrivingText: arrivingText ?? this.arrivingText,
    codeBlock: codeBlock ?? this.codeBlock,
    followEnd: followEnd ?? this.followEnd,
    soundBars: soundBars ?? this.soundBars,
    swap: swap ?? this.swap,
    workMark: workMark ?? this.workMark,
    confirm: confirm ?? this.confirm,
    mentions: mentions ?? this.mentions,
    imageViewer: imageViewer ?? this.imageViewer,
    board: board ?? this.board,
    rating: rating ?? this.rating,
    fileUpload: fileUpload ?? this.fileUpload,
    statusView: statusView ?? this.statusView,
    mark: mark ?? this.mark,
    tag: tag ?? this.tag,
    meter: meter ?? this.meter,
    charts: charts ?? this.charts,
    walletCard: walletCard ?? this.walletCard,
    goal: goal ?? this.goal,
    pane: pane ?? this.pane,
    form: form ?? this.form,
    signIn: signIn ?? this.signIn,
    composer: composer ?? this.composer,
    colorPicker: colorPicker ?? this.colorPicker,
    swipeActions: swipeActions ?? this.swipeActions,
    actionBar: actionBar ?? this.actionBar,
    carousel: carousel ?? this.carousel,
    scrollArea: scrollArea ?? this.scrollArea,
    header: header ?? this.header,
    media: media ?? this.media,
    avatarGroup: avatarGroup ?? this.avatarGroup,
    actionTiles: actionTiles ?? this.actionTiles,
    choiceGroup: choiceGroup ?? this.choiceGroup,
    scaffold: scaffold ?? this.scaffold,
    surface: surface ?? this.surface,
    actionSheet: actionSheet ?? this.actionSheet,
    combobox: combobox ?? this.combobox,
    wheelPicker: wheelPicker ?? this.wheelPicker,
    menuList: menuList ?? this.menuList,
    money: money ?? this.money,
  );

  /// Between [a] and [b].
  static FrostedComponentThemes lerp(
    FrostedComponentThemes a,
    FrostedComponentThemes b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    FrostedStyle l(FrostedStyle x, FrostedStyle y) =>
        FrostedStyle.lerp(x, y, t) ?? const FrostedStyle();
    return FrostedComponentThemes(
      button: l(a.button, b.button),
      iconButton: l(a.iconButton, b.iconButton),
      textField: l(a.textField, b.textField),
      checkbox: l(a.checkbox, b.checkbox),
      radio: l(a.radio, b.radio),
      switchTheme: l(a.switchTheme, b.switchTheme),
      slider: l(a.slider, b.slider),
      chip: l(a.chip, b.chip),
      segmentedButton: l(a.segmentedButton, b.segmentedButton),
      tabBar: l(a.tabBar, b.tabBar),
      listTile: l(a.listTile, b.listTile),
      card: l(a.card, b.card),
      dialog: l(a.dialog, b.dialog),
      sheet: l(a.sheet, b.sheet),
      menu: l(a.menu, b.menu),
      snackBar: l(a.snackBar, b.snackBar),
      tooltip: l(a.tooltip, b.tooltip),
      navigationBar: l(a.navigationBar, b.navigationBar),
      badge: l(a.badge, b.badge),
      avatar: l(a.avatar, b.avatar),
      option: l(a.option, b.option),
      numberField: l(a.numberField, b.numberField),
      datePicker: l(a.datePicker, b.datePicker),
      timePicker: l(a.timePicker, b.timePicker),
      appBar: l(a.appBar, b.appBar),
      navigationDrawer: l(a.navigationDrawer, b.navigationDrawer),
      navigationRail: l(a.navigationRail, b.navigationRail),
      popover: l(a.popover, b.popover),
      hoverCard: l(a.hoverCard, b.hoverCard),
      menuBar: l(a.menuBar, b.menuBar),
      contextMenu: l(a.contextMenu, b.contextMenu),
      command: l(a.command, b.command),
      splitButton: l(a.splitButton, b.splitButton),
      toggleGroup: l(a.toggleGroup, b.toggleGroup),
      buttonGroup: l(a.buttonGroup, b.buttonGroup),
      kbd: l(a.kbd, b.kbd),
      link: l(a.link, b.link),
      banner: l(a.banner, b.banner),
      note: l(a.note, b.note),
      sectionHeader: l(a.sectionHeader, b.sectionHeader),
      keyValue: l(a.keyValue, b.keyValue),
      listSection: l(a.listSection, b.listSection),
      row: l(a.row, b.row),
      divider: l(a.divider, b.divider),
      disclosure: l(a.disclosure, b.disclosure),
      timeline: l(a.timeline, b.timeline),
      table: l(a.table, b.table),
      tree: l(a.tree, b.tree),
      breadcrumb: l(a.breadcrumb, b.breadcrumb),
      pagination: l(a.pagination, b.pagination),
      stepProgress: l(a.stepProgress, b.stepProgress),
      pageDots: l(a.pageDots, b.pageDots),
      calendar: l(a.calendar, b.calendar),
      progress: l(a.progress, b.progress),
      skeleton: l(a.skeleton, b.skeleton),
      animatedRows: l(a.animatedRows, b.animatedRows),
      arrivingText: l(a.arrivingText, b.arrivingText),
      codeBlock: l(a.codeBlock, b.codeBlock),
      followEnd: l(a.followEnd, b.followEnd),
      soundBars: l(a.soundBars, b.soundBars),
      swap: l(a.swap, b.swap),
      workMark: l(a.workMark, b.workMark),
      confirm: l(a.confirm, b.confirm),
      mentions: l(a.mentions, b.mentions),
      imageViewer: l(a.imageViewer, b.imageViewer),
      board: l(a.board, b.board),
      rating: l(a.rating, b.rating),
      fileUpload: l(a.fileUpload, b.fileUpload),
      statusView: l(a.statusView, b.statusView),
      mark: l(a.mark, b.mark),
      tag: l(a.tag, b.tag),
      meter: l(a.meter, b.meter),
      charts: l(a.charts, b.charts),
      walletCard: l(a.walletCard, b.walletCard),
      goal: l(a.goal, b.goal),
      pane: l(a.pane, b.pane),
      form: l(a.form, b.form),
      signIn: l(a.signIn, b.signIn),
      composer: l(a.composer, b.composer),
      colorPicker: l(a.colorPicker, b.colorPicker),
      swipeActions: l(a.swipeActions, b.swipeActions),
      actionBar: l(a.actionBar, b.actionBar),
      carousel: l(a.carousel, b.carousel),
      scrollArea: l(a.scrollArea, b.scrollArea),
      header: l(a.header, b.header),
      media: l(a.media, b.media),
      avatarGroup: l(a.avatarGroup, b.avatarGroup),
      actionTiles: l(a.actionTiles, b.actionTiles),
      choiceGroup: l(a.choiceGroup, b.choiceGroup),
      scaffold: l(a.scaffold, b.scaffold),
      surface: l(a.surface, b.surface),
      actionSheet: l(a.actionSheet, b.actionSheet),
      combobox: l(a.combobox, b.combobox),
      wheelPicker: l(a.wheelPicker, b.wheelPicker),
      menuList: l(a.menuList, b.menuList),
      money: l(a.money, b.money),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FrostedComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < all.length; i++) {
      properties.add(
        DiagnosticsProperty<FrostedStyle>(
          _names[i],
          all[i],
          defaultValue: const FrostedStyle(),
        ),
      );
    }
  }
}
