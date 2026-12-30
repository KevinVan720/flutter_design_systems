/// The style of a component, and the styles of all components in a theme.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

export 'package:ui_core/ui_core.dart' show RawStyle, RawStyleOf;

/// The style of a component: Ledger's name for ui_core's [RawStyle]. A property can have a value for each state, such
/// as [WidgetState.hovered] or [WidgetState.disabled].
///
/// A component takes a property from its own `style`, then from [LedgerComponentThemes], then from the theme. It uses
/// `backgroundColor`, `foregroundColor`, `sideColor`, `overlayColor`, `side`, `shape`, `borderRadius`, `corners`,
/// `padding`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `iconSize`, `depth` and `shadows`. Where that
/// isn't so, its `style` says it.
///
/// ```dart
/// LedgerButton(
///   Text('Export'),
///   onPressed: export,
///   style: LedgerStyle(
///     shape: const WidgetStatePropertyAll(StadiumBorder()),
///     padding: const WidgetStatePropertyAll(
///       EdgeInsets.symmetric(horizontal: 24),
///     ),
///   ),
/// )
/// ```
typedef LedgerStyle = RawStyle;

/// The styles of a component, put together for its states; the first one that has a property gives it. Ledger's name
/// for ui_core's [RawStyleOf].
///
/// ```dart
/// final look = LedgerStyleOf([style, t.components.chip], states);
/// final paper = look.backgroundColor ?? t.surface;
/// ```
typedef LedgerStyleOf = RawStyleOf;

/// The styles of all components in a theme, for [LedgerThemeData.components]. One that is null changes nothing.
///
/// ```dart
/// final theme = LedgerThemeData.light().copyWith(
///   components: const LedgerComponentThemes(
///     chip: LedgerStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
///   ),
/// );
/// ```
@immutable
class LedgerComponentThemes with Diagnosticable {
  /// The given styles; the others are null.
  const LedgerComponentThemes({
    this.button,
    this.filledButton,
    this.inkButton,
    this.textButton,
    this.iconButton,
    this.textField,
    this.chip,
    this.checkbox,
    this.switchTheme,
    this.segmentedControl,
    this.toggleGroup,
    this.badge,
    this.banner,
    this.tooltip,
    this.toast,
    this.dialog,
    this.slip,
    this.radio,
    this.select,
    this.menu,
    this.tabs,
    this.sheet,
    this.sideSheet,
    this.popover,
    this.tag,
    this.pill,
    this.seal,
    this.receipt,
    this.stub,
    this.figure,
    this.leader,
    this.avatar,
    this.slider,
    this.progress,
    this.dataTable,
    this.calendar,
    this.topBar,
    this.navBar,
    this.disclosure,
    this.timeline,
    this.swap,
    this.animatedRows,
    this.arrivingText,
    this.followEnd,
    this.workMark,
    this.codeBlock,
    this.soundBars,
    this.chart,
    this.emptyState,
    this.card,
    this.head,
    this.row,
    this.quickActions,
    this.notice,
    this.pagination,
    this.kbd,
    this.stepper,
    this.divider,
    this.media,
    this.swipeActions,
    this.scrollbar,
    this.actionBar,
    this.carousel,
    this.fileUpload,
    this.confirm,
    this.mentions,
    this.board,
    this.imageViewer,
  });

  /// The style of every [LedgerButton], also under [filledButton], [inkButton] and [textButton].
  final LedgerStyle? button;

  /// The style of every [LedgerButton.filled].
  final LedgerStyle? filledButton;

  /// The style of every [LedgerButton.ink].
  final LedgerStyle? inkButton;

  /// The style of every [LedgerButton.text].
  final LedgerStyle? textButton;

  /// The style of every [LedgerIconButton] and [LedgerBell].
  final LedgerStyle? iconButton;

  /// The style of every text field.
  final LedgerStyle? textField;

  /// The style of every [LedgerChip].
  final LedgerStyle? chip;

  /// The style of every [LedgerCheckbox].
  final LedgerStyle? checkbox;

  /// The style of every [LedgerSwitch].
  final LedgerStyle? switchTheme;

  /// The style of the selected segment of every [LedgerSegmentedControl].
  final LedgerStyle? segmentedControl;

  /// The style of each button in a [LedgerToggleGroup] or [LedgerFilters].
  final LedgerStyle? toggleGroup;

  /// The style of every [LedgerBadge].
  final LedgerStyle? badge;

  /// The style of every [LedgerBanner].
  final LedgerStyle? banner;

  /// The style of every [LedgerTooltip].
  final LedgerStyle? tooltip;

  /// The style of every toast.
  final LedgerStyle? toast;

  /// The style of every [LedgerDialog].
  final LedgerStyle? dialog;

  /// The style of every [LedgerSlip] and of what is built on it.
  final LedgerStyle? slip;

  /// The style of every [LedgerRadio].
  final LedgerStyle? radio;

  /// The style of every [LedgerSelect], [LedgerCombobox] and [LedgerMultiSelect], over [textField].
  final LedgerStyle? select;

  /// The style of every menu, of the lists of a select and a combobox, and of the command palette.
  final LedgerStyle? menu;

  /// The style of every [LedgerTabs].
  final LedgerStyle? tabs;

  /// The style of every bottom sheet and [LedgerActionSheet].
  final LedgerStyle? sheet;

  /// The style of every [LedgerSideSheet].
  final LedgerStyle? sideSheet;

  /// The style of every [LedgerPopover].
  final LedgerStyle? popover;

  /// The style of every [LedgerTag].
  final LedgerStyle? tag;

  /// The style of every [LedgerPill] and [LedgerDateTab].
  final LedgerStyle? pill;

  /// The style of every [LedgerSeal].
  final LedgerStyle? seal;

  /// The style of every [LedgerReceipt], [LedgerSlipBand] and [LedgerSlipHead].
  final LedgerStyle? receipt;

  /// The style of every [LedgerStub].
  final LedgerStyle? stub;

  /// The style of every [LedgerFigure] and [LedgerAmount], and of a statement's total.
  final LedgerStyle? figure;

  /// The style of the line between a name and its value.
  final LedgerStyle? leader;

  /// The style of every [LedgerAvatar], [LedgerMonogram] and [LedgerAvatarStack].
  final LedgerStyle? avatar;

  /// The style of every [LedgerSlider] and [LedgerRangeSlider].
  final LedgerStyle? slider;

  /// The style of every progress bar, progress ring and [LedgerSkeleton].
  final LedgerStyle? progress;

  /// The style of every [LedgerDataTable].
  final LedgerStyle? dataTable;

  /// The style of every calendar and [LedgerWeekStrip].
  final LedgerStyle? calendar;

  /// The style of every app bar, page header and [LedgerBreadcrumb].
  final LedgerStyle? topBar;

  /// The style of every tab bar and sidebar, and of their destinations.
  final LedgerStyle? navBar;

  /// The style of every [LedgerDisclosure].
  final LedgerStyle? disclosure;

  /// The style of every [LedgerTimeline].
  final LedgerStyle? timeline;

  /// The style of every [LedgerSwap].
  final LedgerStyle? swap;

  /// The style of every [LedgerAnimatedRows].
  final LedgerStyle? animatedRows;

  /// The style of every [LedgerArrivingText].
  final LedgerStyle? arrivingText;

  /// The style of every [LedgerFollowEnd].
  final LedgerStyle? followEnd;

  /// The style of every [LedgerWorkMark].
  final LedgerStyle? workMark;

  /// The style of every [LedgerCodeBlock].
  final LedgerStyle? codeBlock;

  /// The style of every [LedgerSoundBars].
  final LedgerStyle? soundBars;

  /// The style of every chart.
  final LedgerStyle? chart;

  /// The style of every empty, error and loading state.
  final LedgerStyle? emptyState;

  /// The style of every bank card.
  final LedgerStyle? card;

  /// The style of the heading of every section, and of its link.
  final LedgerStyle? head;

  /// The style of every row.
  final LedgerStyle? row;

  /// The style of every [LedgerQuickActions].
  final LedgerStyle? quickActions;

  /// The style of every note on a page, such as a [LedgerFlag].
  final LedgerStyle? notice;

  /// The style of every [LedgerPagination] and [LedgerPageDots].
  final LedgerStyle? pagination;

  /// The style of every [LedgerKbd].
  final LedgerStyle? kbd;

  /// The style of every [LedgerStepper].
  final LedgerStyle? stepper;

  /// The style of every [LedgerDivider].
  final LedgerStyle? divider;

  /// The style of every [LedgerMedia].
  final LedgerStyle? media;

  /// The style of each action behind a row.
  final LedgerStyle? swipeActions;

  /// The style of every [LedgerScrollArea].
  final LedgerStyle? scrollbar;

  /// The style of every [LedgerActionBar].
  final LedgerStyle? actionBar;

  /// The style of every [LedgerCarousel].
  final LedgerStyle? carousel;

  /// The style of every [LedgerFileUpload].
  final LedgerStyle? fileUpload;

  /// The style of every control that is slid or held to confirm.
  final LedgerStyle? confirm;

  /// The style of the list of mentions and commands, over [menu].
  final LedgerStyle? mentions;

  /// The style of the cards on every [LedgerBoard].
  final LedgerStyle? board;

  /// The style of every image viewer.
  final LedgerStyle? imageViewer;

  List<LedgerStyle?> get _all => [
    button,
    filledButton,
    inkButton,
    textButton,
    iconButton,
    textField,
    chip,
    checkbox,
    switchTheme,
    segmentedControl,
    toggleGroup,
    badge,
    banner,
    tooltip,
    toast,
    dialog,
    slip,
    radio,
    select,
    menu,
    tabs,
    sheet,
    sideSheet,
    popover,
    tag,
    pill,
    seal,
    receipt,
    stub,
    figure,
    leader,
    avatar,
    slider,
    progress,
    dataTable,
    calendar,
    topBar,
    navBar,
    disclosure,
    timeline,
    swap,
    animatedRows,
    arrivingText,
    followEnd,
    workMark,
    codeBlock,
    soundBars,
    chart,
    emptyState,
    card,
    head,
    row,
    quickActions,
    notice,
    pagination,
    kbd,
    stepper,
    divider,
    media,
    swipeActions,
    scrollbar,
    actionBar,
    carousel,
    fileUpload,
    confirm,
    mentions,
    board,
    imageViewer,
  ];

  static const List<String> _names = [
    'button',
    'filledButton',
    'inkButton',
    'textButton',
    'iconButton',
    'textField',
    'chip',
    'checkbox',
    'switchTheme',
    'segmentedControl',
    'toggleGroup',
    'badge',
    'banner',
    'tooltip',
    'toast',
    'dialog',
    'slip',
    'radio',
    'select',
    'menu',
    'tabs',
    'sheet',
    'sideSheet',
    'popover',
    'tag',
    'pill',
    'seal',
    'receipt',
    'stub',
    'figure',
    'leader',
    'avatar',
    'slider',
    'progress',
    'dataTable',
    'calendar',
    'topBar',
    'navBar',
    'disclosure',
    'timeline',
    'swap',
    'animatedRows',
    'arrivingText',
    'followEnd',
    'workMark',
    'codeBlock',
    'soundBars',
    'chart',
    'emptyState',
    'card',
    'head',
    'row',
    'quickActions',
    'notice',
    'pagination',
    'kbd',
    'stepper',
    'divider',
    'media',
    'swipeActions',
    'scrollbar',
    'actionBar',
    'carousel',
    'fileUpload',
    'confirm',
    'mentions',
    'board',
    'imageViewer',
  ];

  /// Whether none is given.
  bool get isEmpty => _all.every((s) => s == null);

  /// A copy with the given styles replaced.
  LedgerComponentThemes copyWith({
    LedgerStyle? button,
    LedgerStyle? filledButton,
    LedgerStyle? inkButton,
    LedgerStyle? textButton,
    LedgerStyle? iconButton,
    LedgerStyle? textField,
    LedgerStyle? chip,
    LedgerStyle? checkbox,
    LedgerStyle? switchTheme,
    LedgerStyle? segmentedControl,
    LedgerStyle? toggleGroup,
    LedgerStyle? badge,
    LedgerStyle? banner,
    LedgerStyle? tooltip,
    LedgerStyle? toast,
    LedgerStyle? dialog,
    LedgerStyle? slip,
    LedgerStyle? radio,
    LedgerStyle? select,
    LedgerStyle? menu,
    LedgerStyle? tabs,
    LedgerStyle? sheet,
    LedgerStyle? sideSheet,
    LedgerStyle? popover,
    LedgerStyle? tag,
    LedgerStyle? pill,
    LedgerStyle? seal,
    LedgerStyle? receipt,
    LedgerStyle? stub,
    LedgerStyle? figure,
    LedgerStyle? leader,
    LedgerStyle? avatar,
    LedgerStyle? slider,
    LedgerStyle? progress,
    LedgerStyle? dataTable,
    LedgerStyle? calendar,
    LedgerStyle? topBar,
    LedgerStyle? navBar,
    LedgerStyle? disclosure,
    LedgerStyle? timeline,
    LedgerStyle? swap,
    LedgerStyle? animatedRows,
    LedgerStyle? arrivingText,
    LedgerStyle? followEnd,
    LedgerStyle? workMark,
    LedgerStyle? codeBlock,
    LedgerStyle? soundBars,
    LedgerStyle? chart,
    LedgerStyle? emptyState,
    LedgerStyle? card,
    LedgerStyle? head,
    LedgerStyle? row,
    LedgerStyle? quickActions,
    LedgerStyle? notice,
    LedgerStyle? pagination,
    LedgerStyle? kbd,
    LedgerStyle? stepper,
    LedgerStyle? divider,
    LedgerStyle? media,
    LedgerStyle? swipeActions,
    LedgerStyle? scrollbar,
    LedgerStyle? actionBar,
    LedgerStyle? carousel,
    LedgerStyle? fileUpload,
    LedgerStyle? confirm,
    LedgerStyle? mentions,
    LedgerStyle? board,
    LedgerStyle? imageViewer,
  }) => LedgerComponentThemes(
    button: button ?? this.button,
    filledButton: filledButton ?? this.filledButton,
    inkButton: inkButton ?? this.inkButton,
    textButton: textButton ?? this.textButton,
    iconButton: iconButton ?? this.iconButton,
    textField: textField ?? this.textField,
    chip: chip ?? this.chip,
    checkbox: checkbox ?? this.checkbox,
    switchTheme: switchTheme ?? this.switchTheme,
    segmentedControl: segmentedControl ?? this.segmentedControl,
    toggleGroup: toggleGroup ?? this.toggleGroup,
    badge: badge ?? this.badge,
    banner: banner ?? this.banner,
    tooltip: tooltip ?? this.tooltip,
    toast: toast ?? this.toast,
    dialog: dialog ?? this.dialog,
    slip: slip ?? this.slip,
    radio: radio ?? this.radio,
    select: select ?? this.select,
    menu: menu ?? this.menu,
    tabs: tabs ?? this.tabs,
    sheet: sheet ?? this.sheet,
    sideSheet: sideSheet ?? this.sideSheet,
    popover: popover ?? this.popover,
    tag: tag ?? this.tag,
    pill: pill ?? this.pill,
    seal: seal ?? this.seal,
    receipt: receipt ?? this.receipt,
    stub: stub ?? this.stub,
    figure: figure ?? this.figure,
    leader: leader ?? this.leader,
    avatar: avatar ?? this.avatar,
    slider: slider ?? this.slider,
    progress: progress ?? this.progress,
    dataTable: dataTable ?? this.dataTable,
    calendar: calendar ?? this.calendar,
    topBar: topBar ?? this.topBar,
    navBar: navBar ?? this.navBar,
    disclosure: disclosure ?? this.disclosure,
    timeline: timeline ?? this.timeline,
    swap: swap ?? this.swap,
    animatedRows: animatedRows ?? this.animatedRows,
    arrivingText: arrivingText ?? this.arrivingText,
    followEnd: followEnd ?? this.followEnd,
    workMark: workMark ?? this.workMark,
    codeBlock: codeBlock ?? this.codeBlock,
    soundBars: soundBars ?? this.soundBars,
    chart: chart ?? this.chart,
    emptyState: emptyState ?? this.emptyState,
    card: card ?? this.card,
    head: head ?? this.head,
    row: row ?? this.row,
    quickActions: quickActions ?? this.quickActions,
    notice: notice ?? this.notice,
    pagination: pagination ?? this.pagination,
    kbd: kbd ?? this.kbd,
    stepper: stepper ?? this.stepper,
    divider: divider ?? this.divider,
    media: media ?? this.media,
    swipeActions: swipeActions ?? this.swipeActions,
    scrollbar: scrollbar ?? this.scrollbar,
    actionBar: actionBar ?? this.actionBar,
    carousel: carousel ?? this.carousel,
    fileUpload: fileUpload ?? this.fileUpload,
    confirm: confirm ?? this.confirm,
    mentions: mentions ?? this.mentions,
    board: board ?? this.board,
    imageViewer: imageViewer ?? this.imageViewer,
  );

  /// These styles with those of [other] over them, property by property.
  LedgerComponentThemes merge(LedgerComponentThemes? other) {
    if (other == null || other.isEmpty) return this;
    LedgerStyle? m(LedgerStyle? mine, LedgerStyle? theirs) =>
        theirs == null ? mine : theirs.merge(mine);
    return LedgerComponentThemes(
      button: m(button, other.button),
      filledButton: m(filledButton, other.filledButton),
      inkButton: m(inkButton, other.inkButton),
      textButton: m(textButton, other.textButton),
      iconButton: m(iconButton, other.iconButton),
      textField: m(textField, other.textField),
      chip: m(chip, other.chip),
      checkbox: m(checkbox, other.checkbox),
      switchTheme: m(switchTheme, other.switchTheme),
      segmentedControl: m(segmentedControl, other.segmentedControl),
      toggleGroup: m(toggleGroup, other.toggleGroup),
      badge: m(badge, other.badge),
      banner: m(banner, other.banner),
      tooltip: m(tooltip, other.tooltip),
      toast: m(toast, other.toast),
      dialog: m(dialog, other.dialog),
      slip: m(slip, other.slip),
      radio: m(radio, other.radio),
      select: m(select, other.select),
      menu: m(menu, other.menu),
      tabs: m(tabs, other.tabs),
      sheet: m(sheet, other.sheet),
      sideSheet: m(sideSheet, other.sideSheet),
      popover: m(popover, other.popover),
      tag: m(tag, other.tag),
      pill: m(pill, other.pill),
      seal: m(seal, other.seal),
      receipt: m(receipt, other.receipt),
      stub: m(stub, other.stub),
      figure: m(figure, other.figure),
      leader: m(leader, other.leader),
      avatar: m(avatar, other.avatar),
      slider: m(slider, other.slider),
      progress: m(progress, other.progress),
      dataTable: m(dataTable, other.dataTable),
      calendar: m(calendar, other.calendar),
      topBar: m(topBar, other.topBar),
      navBar: m(navBar, other.navBar),
      disclosure: m(disclosure, other.disclosure),
      timeline: m(timeline, other.timeline),
      swap: m(swap, other.swap),
      animatedRows: m(animatedRows, other.animatedRows),
      arrivingText: m(arrivingText, other.arrivingText),
      followEnd: m(followEnd, other.followEnd),
      workMark: m(workMark, other.workMark),
      codeBlock: m(codeBlock, other.codeBlock),
      soundBars: m(soundBars, other.soundBars),
      chart: m(chart, other.chart),
      emptyState: m(emptyState, other.emptyState),
      card: m(card, other.card),
      head: m(head, other.head),
      row: m(row, other.row),
      quickActions: m(quickActions, other.quickActions),
      notice: m(notice, other.notice),
      pagination: m(pagination, other.pagination),
      kbd: m(kbd, other.kbd),
      stepper: m(stepper, other.stepper),
      divider: m(divider, other.divider),
      media: m(media, other.media),
      swipeActions: m(swipeActions, other.swipeActions),
      scrollbar: m(scrollbar, other.scrollbar),
      actionBar: m(actionBar, other.actionBar),
      carousel: m(carousel, other.carousel),
      fileUpload: m(fileUpload, other.fileUpload),
      confirm: m(confirm, other.confirm),
      mentions: m(mentions, other.mentions),
      board: m(board, other.board),
      imageViewer: m(imageViewer, other.imageViewer),
    );
  }

  /// Between [a] and [b] at [t].
  static LedgerComponentThemes lerp(
    LedgerComponentThemes a,
    LedgerComponentThemes b,
    double t,
  ) {
    if (identical(a, b) || t == 0) return a;
    if (t == 1) return b;
    LedgerStyle? l(LedgerStyle? x, LedgerStyle? y) => RawStyle.lerp(x, y, t);
    return LedgerComponentThemes(
      button: l(a.button, b.button),
      filledButton: l(a.filledButton, b.filledButton),
      inkButton: l(a.inkButton, b.inkButton),
      textButton: l(a.textButton, b.textButton),
      iconButton: l(a.iconButton, b.iconButton),
      textField: l(a.textField, b.textField),
      chip: l(a.chip, b.chip),
      checkbox: l(a.checkbox, b.checkbox),
      switchTheme: l(a.switchTheme, b.switchTheme),
      segmentedControl: l(a.segmentedControl, b.segmentedControl),
      toggleGroup: l(a.toggleGroup, b.toggleGroup),
      badge: l(a.badge, b.badge),
      banner: l(a.banner, b.banner),
      tooltip: l(a.tooltip, b.tooltip),
      toast: l(a.toast, b.toast),
      dialog: l(a.dialog, b.dialog),
      slip: l(a.slip, b.slip),
      radio: l(a.radio, b.radio),
      select: l(a.select, b.select),
      menu: l(a.menu, b.menu),
      tabs: l(a.tabs, b.tabs),
      sheet: l(a.sheet, b.sheet),
      sideSheet: l(a.sideSheet, b.sideSheet),
      popover: l(a.popover, b.popover),
      tag: l(a.tag, b.tag),
      pill: l(a.pill, b.pill),
      seal: l(a.seal, b.seal),
      receipt: l(a.receipt, b.receipt),
      stub: l(a.stub, b.stub),
      figure: l(a.figure, b.figure),
      leader: l(a.leader, b.leader),
      avatar: l(a.avatar, b.avatar),
      slider: l(a.slider, b.slider),
      progress: l(a.progress, b.progress),
      dataTable: l(a.dataTable, b.dataTable),
      calendar: l(a.calendar, b.calendar),
      topBar: l(a.topBar, b.topBar),
      navBar: l(a.navBar, b.navBar),
      disclosure: l(a.disclosure, b.disclosure),
      timeline: l(a.timeline, b.timeline),
      swap: l(a.swap, b.swap),
      animatedRows: l(a.animatedRows, b.animatedRows),
      arrivingText: l(a.arrivingText, b.arrivingText),
      followEnd: l(a.followEnd, b.followEnd),
      workMark: l(a.workMark, b.workMark),
      codeBlock: l(a.codeBlock, b.codeBlock),
      soundBars: l(a.soundBars, b.soundBars),
      chart: l(a.chart, b.chart),
      emptyState: l(a.emptyState, b.emptyState),
      card: l(a.card, b.card),
      head: l(a.head, b.head),
      row: l(a.row, b.row),
      quickActions: l(a.quickActions, b.quickActions),
      notice: l(a.notice, b.notice),
      pagination: l(a.pagination, b.pagination),
      kbd: l(a.kbd, b.kbd),
      stepper: l(a.stepper, b.stepper),
      divider: l(a.divider, b.divider),
      media: l(a.media, b.media),
      swipeActions: l(a.swipeActions, b.swipeActions),
      scrollbar: l(a.scrollbar, b.scrollbar),
      actionBar: l(a.actionBar, b.actionBar),
      carousel: l(a.carousel, b.carousel),
      fileUpload: l(a.fileUpload, b.fileUpload),
      confirm: l(a.confirm, b.confirm),
      mentions: l(a.mentions, b.mentions),
      board: l(a.board, b.board),
      imageViewer: l(a.imageViewer, b.imageViewer),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LedgerComponentThemes && listEquals(other._all, _all);

  @override
  int get hashCode => Object.hashAll(_all);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    final all = _all;
    for (var i = 0; i < all.length; i++) {
      properties.add(
        DiagnosticsProperty<LedgerStyle>(_names[i], all[i], defaultValue: null),
      );
    }
  }
}
