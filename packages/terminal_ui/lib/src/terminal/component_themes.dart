/// The styles of all components.
library;

import 'package:flutter/foundation.dart';
import 'package:ui_core/ui_core.dart';

import 'style.dart';
import 'theme.dart';

/// The styles of all components, for the whole app; it is [TermThemeData.components].
///
/// A component takes a value from its own `style` first, then from here, then from the rest of the theme.
///
/// ```dart
/// final theme = TermThemeData.dark().copyWith(
///   components: const TermComponentThemes(
///     button: TermStyle(foregroundColor: WidgetStatePropertyAll(Color(0xFFE3C46F))),
///   ),
/// );
/// ```
@immutable
class TermComponentThemes with Diagnosticable {
  /// The given styles; the others stay Terminal's.
  const TermComponentThemes({
    this.button,
    this.filledButton,
    this.destructiveButton,
    this.iconButton,
    this.link,
    this.toggleGroup,
    this.splitButton,
    this.chip,
    this.tag,
    this.badge,
    this.key,
    this.textField,
    this.select,
    this.checkbox,
    this.radio,
    this.switchTheme,
    this.slider,
    this.rating,
    this.otpField,
    this.calendar,
    this.colorPicker,
    this.topBar,
    this.tabBar,
    this.navigationBar,
    this.sideBar,
    this.statusLine,
    this.breadcrumb,
    this.pagination,
    this.steps,
    this.menuBar,
    this.pane,
    this.listTile,
    this.sectionHeader,
    this.disclosure,
    this.table,
    this.tree,
    this.timeline,
    this.avatar,
    this.divider,
    this.scrollbar,
    this.splitView,
    this.descriptionList,
    this.emptyState,
    this.media,
    this.menu,
    this.dialog,
    this.sheet,
    this.popover,
    this.tooltip,
    this.buttonGroup,
    this.caret,
    this.contextMenu,
    this.toast,
    this.banner,
    this.progress,
    this.spinner,
    this.meter,
    this.skeleton,
    this.animatedRows,
    this.arrivingText,
    this.codeBlock,
    this.counter,
    this.followEnd,
    this.soundBars,
    this.swap,
    this.workMark,
    this.confirm,
    this.mentions,
    this.imageViewer,
    this.board,
    this.chart,
  });

  /// The style of every [TermButton] with brackets.
  final TermStyle? button;

  /// The style of every [TermButton.filled].
  final TermStyle? filledButton;

  /// The style of every button that deletes something, over the one of its kind.
  final TermStyle? destructiveButton;

  /// The style of every [TermIconButton], and of the buttons of a [TermNumberField].
  final TermStyle? iconButton;

  /// The style of every [TermLink].
  final TermStyle? link;

  /// The style of every [TermToggleGroup].
  final TermStyle? toggleGroup;

  /// The style of every [TermSplitButton].
  final TermStyle? splitButton;

  /// The style of every [TermChip].
  final TermStyle? chip;

  /// The style of every [TermTag], and of the tags in a [TermTagInput].
  final TermStyle? tag;

  /// The style of every [TermBadge].
  final TermStyle? badge;

  /// The style of every [TermKey].
  final TermStyle? key;

  /// The style of every [TermTextField] and of the other fields that are typed in, such as [TermCombobox]; also of
  /// [TermFileField].
  final TermStyle? textField;

  /// The style of every [TermSelect], and of the fields of the date pickers.
  final TermStyle? select;

  /// The style of every [TermCheckbox].
  final TermStyle? checkbox;

  /// The style of every [TermRadio].
  final TermStyle? radio;

  /// The style of every [TermSwitch].
  final TermStyle? switchTheme;

  /// The style of every [TermSlider] and [TermRangeSlider].
  final TermStyle? slider;

  /// The style of every [TermRating].
  final TermStyle? rating;

  /// The style of every [TermOtpField].
  final TermStyle? otpField;

  /// The style of every [TermCalendar], also in a date picker.
  final TermStyle? calendar;

  /// The style of every [TermColorPicker].
  final TermStyle? colorPicker;

  /// The style of every [TermTopBar].
  final TermStyle? topBar;

  /// The style of every [TermTabBar].
  final TermStyle? tabBar;

  /// The style of every [TermNavigationBar].
  final TermStyle? navigationBar;

  /// The style of every [TermSideBar] and [TermNavigationRail].
  final TermStyle? sideBar;

  /// The style of every [TermStatusLine].
  final TermStyle? statusLine;

  /// The style of every [TermBreadcrumb].
  final TermStyle? breadcrumb;

  /// The style of every [TermPagination] and [TermPageDots].
  final TermStyle? pagination;

  /// The style of every [TermSteps].
  final TermStyle? steps;

  /// The style of the titles in every [TermMenuBar].
  final TermStyle? menuBar;

  /// The style of every [TermPane], and of the components that are drawn in one.
  final TermStyle? pane;

  /// The style of every [TermListTile], and of the rows of a [TermReorderableList].
  final TermStyle? listTile;

  /// The style of every [TermSectionHeader].
  final TermStyle? sectionHeader;

  /// The style of every [TermDisclosure].
  final TermStyle? disclosure;

  /// The style of every [TermTable] and [TermDataTable].
  final TermStyle? table;

  /// The style of every [TermTree].
  final TermStyle? tree;

  /// The style of every [TermTimeline].
  final TermStyle? timeline;

  /// The style of every [TermAvatar] and [TermAvatarGroup].
  final TermStyle? avatar;

  /// The style of every [TermDivider].
  final TermStyle? divider;

  /// The style of the scroll bar of every [TermScrollArea].
  final TermStyle? scrollbar;

  /// The style of the divider of every [TermSplitView].
  final TermStyle? splitView;

  /// The style of every [TermDescriptionList].
  final TermStyle? descriptionList;

  /// The style of every [TermEmptyState] and [TermStatusView].
  final TermStyle? emptyState;

  /// The style of every [TermMedia].
  final TermStyle? media;

  /// The style of the rows of every menu and list of options, such as those of a [TermSelect] or a
  /// [TermCommandPalette].
  final TermStyle? menu;

  /// The style of every [TermDialog] and [TermConfirmDialog].
  final TermStyle? dialog;

  /// The style of every [TermSheet], [TermSideSheet] and [TermActionSheet].
  final TermStyle? sheet;

  /// The style of every [TermPopover] and [TermHoverCard].
  final TermStyle? popover;

  /// The style of every [TermTooltip].
  final TermStyle? tooltip;

  /// The style of every [TermButtonGroup].
  final TermStyle? buttonGroup;

  /// The style of every [TermCaret].
  final TermStyle? caret;

  /// The style of every [TermContextMenu], over [menu].
  final TermStyle? contextMenu;

  /// The style of every [TermToast].
  final TermStyle? toast;

  /// The style of every [TermBanner].
  final TermStyle? banner;

  /// The style of every [TermProgressBar].
  final TermStyle? progress;

  /// The style of every [TermSpinner], and of a [TermPullToRefresh].
  final TermStyle? spinner;

  /// The style of every [TermMeter].
  final TermStyle? meter;

  /// The style of every [TermSkeleton].
  final TermStyle? skeleton;

  /// The style of every [TermAnimatedRows].
  final TermStyle? animatedRows;

  /// The style of every [TermArrivingText].
  final TermStyle? arrivingText;

  /// The style of every [TermCodeBlock].
  final TermStyle? codeBlock;

  /// The style of every [TermCounter].
  final TermStyle? counter;

  /// The style of every [TermFollowEnd].
  final TermStyle? followEnd;

  /// The style of every [TermSoundBars].
  final TermStyle? soundBars;

  /// The style of every [TermSwap].
  final TermStyle? swap;

  /// The style of every [TermWorkMark].
  final TermStyle? workMark;

  /// The style of every [TermSlideToConfirm] and [TermHoldToConfirm].
  final TermStyle? confirm;

  /// The style of the list of every [TermMentions].
  final TermStyle? mentions;

  /// The style of the line below the pictures of [showTermImageViewer], and of the label of a [TermThumbnail].
  final TermStyle? imageViewer;

  /// The style of the cards of every [TermBoard].
  final TermStyle? board;

  /// The style of every chart: [TermSparkline], [TermBarChart], [TermLineChart] and [TermAreaChart].
  final TermStyle? chart;

  /// A copy with the given values replaced.
  TermComponentThemes copyWith({
    TermStyle? button,
    TermStyle? filledButton,
    TermStyle? destructiveButton,
    TermStyle? iconButton,
    TermStyle? link,
    TermStyle? toggleGroup,
    TermStyle? splitButton,
    TermStyle? chip,
    TermStyle? tag,
    TermStyle? badge,
    TermStyle? key,
    TermStyle? textField,
    TermStyle? select,
    TermStyle? checkbox,
    TermStyle? radio,
    TermStyle? switchTheme,
    TermStyle? slider,
    TermStyle? rating,
    TermStyle? otpField,
    TermStyle? calendar,
    TermStyle? colorPicker,
    TermStyle? topBar,
    TermStyle? tabBar,
    TermStyle? navigationBar,
    TermStyle? sideBar,
    TermStyle? statusLine,
    TermStyle? breadcrumb,
    TermStyle? pagination,
    TermStyle? steps,
    TermStyle? menuBar,
    TermStyle? pane,
    TermStyle? listTile,
    TermStyle? sectionHeader,
    TermStyle? disclosure,
    TermStyle? table,
    TermStyle? tree,
    TermStyle? timeline,
    TermStyle? avatar,
    TermStyle? divider,
    TermStyle? scrollbar,
    TermStyle? splitView,
    TermStyle? descriptionList,
    TermStyle? emptyState,
    TermStyle? media,
    TermStyle? menu,
    TermStyle? dialog,
    TermStyle? sheet,
    TermStyle? popover,
    TermStyle? tooltip,
    TermStyle? buttonGroup,
    TermStyle? caret,
    TermStyle? contextMenu,
    TermStyle? toast,
    TermStyle? banner,
    TermStyle? progress,
    TermStyle? spinner,
    TermStyle? meter,
    TermStyle? skeleton,
    TermStyle? animatedRows,
    TermStyle? arrivingText,
    TermStyle? codeBlock,
    TermStyle? counter,
    TermStyle? followEnd,
    TermStyle? soundBars,
    TermStyle? swap,
    TermStyle? workMark,
    TermStyle? confirm,
    TermStyle? mentions,
    TermStyle? imageViewer,
    TermStyle? board,
    TermStyle? chart,
  }) => TermComponentThemes(
    button: button ?? this.button,
    filledButton: filledButton ?? this.filledButton,
    destructiveButton: destructiveButton ?? this.destructiveButton,
    iconButton: iconButton ?? this.iconButton,
    link: link ?? this.link,
    toggleGroup: toggleGroup ?? this.toggleGroup,
    splitButton: splitButton ?? this.splitButton,
    chip: chip ?? this.chip,
    tag: tag ?? this.tag,
    badge: badge ?? this.badge,
    key: key ?? this.key,
    textField: textField ?? this.textField,
    select: select ?? this.select,
    checkbox: checkbox ?? this.checkbox,
    radio: radio ?? this.radio,
    switchTheme: switchTheme ?? this.switchTheme,
    slider: slider ?? this.slider,
    rating: rating ?? this.rating,
    otpField: otpField ?? this.otpField,
    calendar: calendar ?? this.calendar,
    colorPicker: colorPicker ?? this.colorPicker,
    topBar: topBar ?? this.topBar,
    tabBar: tabBar ?? this.tabBar,
    navigationBar: navigationBar ?? this.navigationBar,
    sideBar: sideBar ?? this.sideBar,
    statusLine: statusLine ?? this.statusLine,
    breadcrumb: breadcrumb ?? this.breadcrumb,
    pagination: pagination ?? this.pagination,
    steps: steps ?? this.steps,
    menuBar: menuBar ?? this.menuBar,
    pane: pane ?? this.pane,
    listTile: listTile ?? this.listTile,
    sectionHeader: sectionHeader ?? this.sectionHeader,
    disclosure: disclosure ?? this.disclosure,
    table: table ?? this.table,
    tree: tree ?? this.tree,
    timeline: timeline ?? this.timeline,
    avatar: avatar ?? this.avatar,
    divider: divider ?? this.divider,
    scrollbar: scrollbar ?? this.scrollbar,
    splitView: splitView ?? this.splitView,
    descriptionList: descriptionList ?? this.descriptionList,
    emptyState: emptyState ?? this.emptyState,
    media: media ?? this.media,
    menu: menu ?? this.menu,
    dialog: dialog ?? this.dialog,
    sheet: sheet ?? this.sheet,
    popover: popover ?? this.popover,
    tooltip: tooltip ?? this.tooltip,
    buttonGroup: buttonGroup ?? this.buttonGroup,
    caret: caret ?? this.caret,
    contextMenu: contextMenu ?? this.contextMenu,
    toast: toast ?? this.toast,
    banner: banner ?? this.banner,
    progress: progress ?? this.progress,
    spinner: spinner ?? this.spinner,
    meter: meter ?? this.meter,
    skeleton: skeleton ?? this.skeleton,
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
    chart: chart ?? this.chart,
  );

  /// Between [a] and [b] at [t].
  static TermComponentThemes lerp(
    TermComponentThemes a,
    TermComponentThemes b,
    double t,
  ) {
    if (identical(a, b)) return a;
    TermStyle? s(TermStyle? x, TermStyle? y) => RawStyle.lerp(x, y, t);
    return TermComponentThemes(
      button: s(a.button, b.button),
      filledButton: s(a.filledButton, b.filledButton),
      destructiveButton: s(a.destructiveButton, b.destructiveButton),
      iconButton: s(a.iconButton, b.iconButton),
      link: s(a.link, b.link),
      toggleGroup: s(a.toggleGroup, b.toggleGroup),
      splitButton: s(a.splitButton, b.splitButton),
      chip: s(a.chip, b.chip),
      tag: s(a.tag, b.tag),
      badge: s(a.badge, b.badge),
      key: s(a.key, b.key),
      textField: s(a.textField, b.textField),
      select: s(a.select, b.select),
      checkbox: s(a.checkbox, b.checkbox),
      radio: s(a.radio, b.radio),
      switchTheme: s(a.switchTheme, b.switchTheme),
      slider: s(a.slider, b.slider),
      rating: s(a.rating, b.rating),
      otpField: s(a.otpField, b.otpField),
      calendar: s(a.calendar, b.calendar),
      colorPicker: s(a.colorPicker, b.colorPicker),
      topBar: s(a.topBar, b.topBar),
      tabBar: s(a.tabBar, b.tabBar),
      navigationBar: s(a.navigationBar, b.navigationBar),
      sideBar: s(a.sideBar, b.sideBar),
      statusLine: s(a.statusLine, b.statusLine),
      breadcrumb: s(a.breadcrumb, b.breadcrumb),
      pagination: s(a.pagination, b.pagination),
      steps: s(a.steps, b.steps),
      menuBar: s(a.menuBar, b.menuBar),
      pane: s(a.pane, b.pane),
      listTile: s(a.listTile, b.listTile),
      sectionHeader: s(a.sectionHeader, b.sectionHeader),
      disclosure: s(a.disclosure, b.disclosure),
      table: s(a.table, b.table),
      tree: s(a.tree, b.tree),
      timeline: s(a.timeline, b.timeline),
      avatar: s(a.avatar, b.avatar),
      divider: s(a.divider, b.divider),
      scrollbar: s(a.scrollbar, b.scrollbar),
      splitView: s(a.splitView, b.splitView),
      descriptionList: s(a.descriptionList, b.descriptionList),
      emptyState: s(a.emptyState, b.emptyState),
      media: s(a.media, b.media),
      menu: s(a.menu, b.menu),
      dialog: s(a.dialog, b.dialog),
      sheet: s(a.sheet, b.sheet),
      popover: s(a.popover, b.popover),
      tooltip: s(a.tooltip, b.tooltip),
      buttonGroup: s(a.buttonGroup, b.buttonGroup),
      caret: s(a.caret, b.caret),
      contextMenu: s(a.contextMenu, b.contextMenu),
      toast: s(a.toast, b.toast),
      banner: s(a.banner, b.banner),
      progress: s(a.progress, b.progress),
      spinner: s(a.spinner, b.spinner),
      meter: s(a.meter, b.meter),
      skeleton: s(a.skeleton, b.skeleton),
      animatedRows: s(a.animatedRows, b.animatedRows),
      arrivingText: s(a.arrivingText, b.arrivingText),
      codeBlock: s(a.codeBlock, b.codeBlock),
      counter: s(a.counter, b.counter),
      followEnd: s(a.followEnd, b.followEnd),
      soundBars: s(a.soundBars, b.soundBars),
      swap: s(a.swap, b.swap),
      workMark: s(a.workMark, b.workMark),
      confirm: s(a.confirm, b.confirm),
      mentions: s(a.mentions, b.mentions),
      imageViewer: s(a.imageViewer, b.imageViewer),
      board: s(a.board, b.board),
      chart: s(a.chart, b.chart),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is TermComponentThemes &&
      other.button == button &&
      other.filledButton == filledButton &&
      other.destructiveButton == destructiveButton &&
      other.iconButton == iconButton &&
      other.link == link &&
      other.toggleGroup == toggleGroup &&
      other.splitButton == splitButton &&
      other.chip == chip &&
      other.tag == tag &&
      other.badge == badge &&
      other.key == key &&
      other.textField == textField &&
      other.select == select &&
      other.checkbox == checkbox &&
      other.radio == radio &&
      other.switchTheme == switchTheme &&
      other.slider == slider &&
      other.rating == rating &&
      other.otpField == otpField &&
      other.calendar == calendar &&
      other.colorPicker == colorPicker &&
      other.topBar == topBar &&
      other.tabBar == tabBar &&
      other.navigationBar == navigationBar &&
      other.sideBar == sideBar &&
      other.statusLine == statusLine &&
      other.breadcrumb == breadcrumb &&
      other.pagination == pagination &&
      other.steps == steps &&
      other.menuBar == menuBar &&
      other.pane == pane &&
      other.listTile == listTile &&
      other.sectionHeader == sectionHeader &&
      other.disclosure == disclosure &&
      other.table == table &&
      other.tree == tree &&
      other.timeline == timeline &&
      other.avatar == avatar &&
      other.divider == divider &&
      other.scrollbar == scrollbar &&
      other.splitView == splitView &&
      other.descriptionList == descriptionList &&
      other.emptyState == emptyState &&
      other.media == media &&
      other.menu == menu &&
      other.dialog == dialog &&
      other.sheet == sheet &&
      other.popover == popover &&
      other.tooltip == tooltip &&
      other.buttonGroup == buttonGroup &&
      other.caret == caret &&
      other.contextMenu == contextMenu &&
      other.toast == toast &&
      other.banner == banner &&
      other.progress == progress &&
      other.spinner == spinner &&
      other.meter == meter &&
      other.skeleton == skeleton &&
      other.animatedRows == animatedRows &&
      other.arrivingText == arrivingText &&
      other.codeBlock == codeBlock &&
      other.counter == counter &&
      other.followEnd == followEnd &&
      other.soundBars == soundBars &&
      other.swap == swap &&
      other.workMark == workMark &&
      other.confirm == confirm &&
      other.mentions == mentions &&
      other.imageViewer == imageViewer &&
      other.board == board &&
      other.chart == chart;

  @override
  int get hashCode => Object.hashAll([
    button,
    filledButton,
    destructiveButton,
    iconButton,
    link,
    toggleGroup,
    splitButton,
    chip,
    tag,
    badge,
    key,
    textField,
    select,
    checkbox,
    radio,
    switchTheme,
    slider,
    rating,
    otpField,
    calendar,
    colorPicker,
    topBar,
    tabBar,
    navigationBar,
    sideBar,
    statusLine,
    breadcrumb,
    pagination,
    steps,
    menuBar,
    pane,
    listTile,
    sectionHeader,
    disclosure,
    table,
    tree,
    timeline,
    avatar,
    divider,
    scrollbar,
    splitView,
    descriptionList,
    emptyState,
    media,
    menu,
    dialog,
    sheet,
    popover,
    tooltip,
    buttonGroup,
    caret,
    contextMenu,
    toast,
    banner,
    progress,
    spinner,
    meter,
    skeleton,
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
    chart,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    for (final (name, value) in <(String, TermStyle?)>[
      ('button', button),
      ('filledButton', filledButton),
      ('destructiveButton', destructiveButton),
      ('iconButton', iconButton),
      ('link', link),
      ('toggleGroup', toggleGroup),
      ('splitButton', splitButton),
      ('chip', chip),
      ('tag', tag),
      ('badge', badge),
      ('key', key),
      ('textField', textField),
      ('select', select),
      ('checkbox', checkbox),
      ('radio', radio),
      ('switchTheme', switchTheme),
      ('slider', slider),
      ('rating', rating),
      ('otpField', otpField),
      ('calendar', calendar),
      ('colorPicker', colorPicker),
      ('topBar', topBar),
      ('tabBar', tabBar),
      ('navigationBar', navigationBar),
      ('sideBar', sideBar),
      ('statusLine', statusLine),
      ('breadcrumb', breadcrumb),
      ('pagination', pagination),
      ('steps', steps),
      ('menuBar', menuBar),
      ('pane', pane),
      ('listTile', listTile),
      ('sectionHeader', sectionHeader),
      ('disclosure', disclosure),
      ('table', table),
      ('tree', tree),
      ('timeline', timeline),
      ('avatar', avatar),
      ('divider', divider),
      ('scrollbar', scrollbar),
      ('splitView', splitView),
      ('descriptionList', descriptionList),
      ('emptyState', emptyState),
      ('media', media),
      ('menu', menu),
      ('dialog', dialog),
      ('sheet', sheet),
      ('popover', popover),
      ('tooltip', tooltip),
      ('buttonGroup', buttonGroup),
      ('caret', caret),
      ('contextMenu', contextMenu),
      ('toast', toast),
      ('banner', banner),
      ('progress', progress),
      ('spinner', spinner),
      ('meter', meter),
      ('skeleton', skeleton),
      ('animatedRows', animatedRows),
      ('arrivingText', arrivingText),
      ('codeBlock', codeBlock),
      ('counter', counter),
      ('followEnd', followEnd),
      ('soundBars', soundBars),
      ('swap', swap),
      ('workMark', workMark),
      ('confirm', confirm),
      ('mentions', mentions),
      ('imageViewer', imageViewer),
      ('board', board),
      ('chart', chart),
    ]) {
      properties.add(
        DiagnosticsProperty<TermStyle>(name, value, defaultValue: null),
      );
    }
  }
}
