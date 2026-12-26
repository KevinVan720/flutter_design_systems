part of '../stint_gloss.dart';

const _places = [
  LucideIcons.sun,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.sparkles,
  LucideIcons.settings2,
];

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => GlossToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  GlossThemeData get theme => GlossTheme.of(context);
  final search = TextEditingController();
  late final tasksTable = _TaskTable(c);
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, GlossTreeController<String>.new);
  late final budget = BudgetText(c);
  bool deciding = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// [key] held with the platform's shortcut key: "⌘ S" on macOS and iOS,
  /// "Ctrl+S" elsewhere.
  String shortcut(LogicalKeyboardKey key) => stintShortcut(context, key);

  @override
  void dispose() {
    search.dispose();
    tasksTable.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (deciding) return false;
    deciding = true;
    try {
      final choice = await showGlossDialog<bool>(
        context: context,
        builder: (ctx) => GlossDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            GlossDialogAction(
              label: Text(w.cancel),
              onPressed: () => Navigator.pop(ctx),
            ),
            // Discard throws the edits away.
            GlossDialogAction(
              label: Text(w.discard),
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
            ),
            GlossDialogAction(
              label: Text(w.save),
              isDefaultAction: true,
              onPressed: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      return mounted && choice != null && (!choice || c.saveTask());
    } finally {
      deciding = false;
    }
  }

  Future<void> go(Place place) async {
    if (!await mayLeave() || !mounted) return;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(place);
  }

  Future<void> open(Task task) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      c.openTask(task);
    }
  }

  void save() {
    if (c.signedIn && c.draft?.dirty == true && c.saveTask()) {
      releaseSaveFocus();
      showGlossToast(notices.forDetail(context), Text(w.saved));
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding || c.tourStep != null) return;
    showGlossCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          GlossCommand(
            label: Text(w.place(p)),
            icon: Icon(_places[p.index]),
            onPressed: () => go(p),
          ),
        GlossCommand(
          label: Text(w.addEntry),
          icon: Icon(LucideIcons.plus),
          onPressed: addTime,
        ),
        GlossCommand(
          label: Text(w.takeTour),
          icon: Icon(LucideIcons.circleQuestionMark),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          GlossCommand(
            label: Text(w.save),
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// Whether the places stand along the window's foot: five fill it, and
  /// Settings opens from Today.
  bool get onPhone => MediaQuery.sizeOf(context).width < 600;

  Widget get command => GlossIconButton(
    tooltip: '${w.commands}  ${shortcut(LogicalKeyboardKey.keyK)}',
    icon: const Icon(LucideIcons.search, size: 18),
    onPressed: palette,
  );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => GlossStateView(
      state: GlossState.error,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        GlossButton(
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: GlossWell(
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.all(16),
              child: GlossSkeleton(height: 25),
            ),
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return GlossScreen(
          body: GlossStateView(
            state: GlossState.empty,
            title: Text(w.signedOut),
            actions: [
              GlossButton.filled(
                child: Text(w.returnToStudio),
                onPressed: () => c.signIn(true),
              ),
            ],
          ),
        );
      }
      final width = MediaQuery.sizeOf(ctx).width;
      final places = onPhone ? Place.bar : Place.values;
      return GlossTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            GlossTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              body: w.tour[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: RawAdaptiveShell(
          mode: width < GlossMetrics.railBreakpoint
              ? RawNavigationMode.bar
              : width < GlossMetrics.sidebarBreakpoint
              ? RawNavigationMode.rail
              : RawNavigationMode.sidebar,
          showNavigation: c.draft == null && c.openedProject == null,
          destinations: [
            for (final p in places)
              RawNavigationDestination(
                label: w.place(p),
                icon: Icon(_places[p.index]),
              ),
          ],
          selectedIndex: places.indexOf(onPhone ? c.place.inBar : c.place),
          onDestinationSelected: (i) => go(places[i]),
          destinationBuilder: (context, item, details) {
            final side = details.mode == RawNavigationMode.sidebar;
            final rail = details.mode == RawNavigationMode.rail;
            final states = details.states;
            final selected = states.contains(WidgetState.selected);
            final colors = theme.colors;
            final ink = selected
                ? side && colors.brightness == Brightness.dark
                      ? colors.text
                      : colors.jadeText
                : colors.textSecondary;
            final glyph = IconTheme(
              data: IconThemeData(size: 20, color: ink),
              child: item.icon,
            );
            // Words on the bar's chrome are letterpressed, as the package's
            // own bottom bar presses its labels.
            final label = StintTitle(
              item.label,
              alignment: side
                  ? AlignmentDirectional.centerStart
                  : Alignment.center,
              style: glossLetterpress(
                (side ? theme.textTheme.label : theme.textTheme.caption)
                    .copyWith(color: ink),
                colors,
              ),
            );
            // As the package's sidebar does: the current place is the panel's
            // floor lit, a jade gel level with it, and a row under the pointer
            // takes the pale glaze; neither is a plate set on the panel.
            final face = !side
                ? GlossSurfaceDecoration.well(colors, radius: 14)
                : selected
                ? glossLitFloor(colors, radius: 12)
                : glossRowGlaze(colors, highlight: 1, radius: 12);
            final clear = colors.page.withValues(alpha: 0);
            final active =
                selected ||
                states.contains(WidgetState.pressed) ||
                states.contains(WidgetState.hovered);
            final surface =
                (active
                        ? face
                        : GlossSurfaceDecoration(
                            top: clear,
                            middle: clear,
                            bottom: clear,
                            foreground: ink,
                            radius: 14,
                          ))
                    .copyWith(
                      focus: glossFocusOf(
                        colors,
                        focused: states.contains(WidgetState.focused),
                      ),
                    );
            final tile = Padding(
              padding: const EdgeInsets.all(3),
              child: GlossSurface(
                decoration: surface,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: side ? 12 : 1,
                    vertical: side ? 10 : 6,
                  ),
                  child: side
                      ? Row(
                          spacing: 12,
                          children: [
                            glyph,
                            Expanded(child: label),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 2,
                          children: [glyph, if (!rail) label],
                        ),
                ),
              ),
            );
            return rail ? GlossTooltip(message: item.label, child: tile) : tile;
          },
          navigationBuilder: (context, nav) {
            if (nav.mode == RawNavigationMode.bar) {
              final style = theme.textTheme.caption;
              // Each place's slot is its label plus breathing room. When every
              // slot fits an even share of the bar they sit in equal shares;
              // only a label too long for one (200% text) widens its own.
              final slots = [
                for (final p in places)
                  (TextPainter.computeWidth(
                            text: TextSpan(text: w.place(p), style: style),
                            textDirection: Directionality.of(context),
                            textScaler: MediaQuery.textScalerOf(context),
                          ) +
                          18)
                      .ceil(),
              ];
              final share =
                  (MediaQuery.sizeOf(context).width - 8) / places.length;
              final even = slots.every((slot) => slot <= share);
              return GlossBar(
                edge: AxisDirection.up,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Row(
                      children: [
                        for (var i = 0; i < places.length; i++)
                          Expanded(
                            flex: even ? 1 : slots[i],
                            child: nav.destinations[i],
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }
            final side = nav.mode == RawNavigationMode.sidebar;
            return SizedBox(
              width: side ? 240 : 68,
              child: GlossBar(
                // GlossBar reads a side edge in reading order and mirrors it
                // itself: right is the rail's trailing edge, against the page,
                // in Arabic too.
                edge: AxisDirection.right,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: GlossTopBar.height,
                          // The sidebar's wordmark starts on the places' icon
                          // line, 3 px around each plate and 12 px inside it;
                          // the rail's mark sits on its centre line.
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: side ? 15 : 8,
                              end: 8,
                            ),
                            child: Align(
                              alignment: side
                                  ? AlignmentDirectional.centerStart
                                  : Alignment.center,
                              child: side
                                  ? Text(
                                      'Stint',
                                      style: glossLetterpress(
                                        theme.textTheme.title,
                                        theme.colors,
                                      ),
                                    )
                                  : Icon(
                                      LucideIcons.timer,
                                      color: theme.colors.jadeText,
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(height: GlossSpacing.tight),
                        ...nav.destinations,
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
          body: Semantics(
            container: true,
            child: StintPane.body(
              child: switch (c.place) {
                Place.today => today(),
                Place.tasks => tasks(),
                Place.projects => projectsPlace(),
                Place.time => time(),
                Place.assistant => assistant(),
                Place.settings => settings(),
              },
            ),
          ),
        ),
      );
    },
  );

  Widget weekChart(DateTime week) {
    final days = List.generate(7, (i) => addDays(week, i));
    final minutes = c.dailyMinutes(week);
    final labels = [for (final day in days) w.weekdayShort(day)];
    // The week's gel is Today's (jadeInk, the preset's gel where it reads):
    // the chart's own set of gels is fixed green whatever the palette.
    final series = [
      GlossSeries(w.logged, [
        for (final m in minutes) m / 60,
      ], color: GlossTheme.of(context).colors.jadeText),
    ];
    final values = [
      for (final (i, day) in days.indexed)
        '${w.weekday(day)} ${w.duration(minutes[i])}',
    ];
    // GlossBarChart sizes its axis type by the reader's text scale itself, so
    // the chart only grows taller to keep its plot as the labels grow. (A
    // FittedBox scaled the type a second time: at 2x the day names stood
    // larger than the page's own words.)
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    final height = 155.0 * scale.clamp(1.0, 1.6);
    return Semantics(
      label: w.logged,
      value: values.join(w.listSeparator),
      child: ExcludeSemantics(
        child: GlossBarChart(
          labels: labels,
          series: series,
          // Hours as the week reads them everywhere (4h, 30m), never a bare
          // or decimal figure.
          valueFormat: RawChartValueFormat.custom(
            (hours, _, _) => w.duration((hours * 60).round()),
          ),
          semanticLabel: w.logged,
          height: height,
        ),
      ),
    );
  }
}

/// One of Stint's pages on Gloss's screen: in a wide window in the middle of its
/// room, its bar's strip and its foot's line from edge to edge.
class _Page extends StatelessWidget {
  const _Page({
    this.topBar,
    this.scroll = true,
    this.fullBleed = false,
    this.footer,
    required this.body,
  });
  final Widget? topBar;
  final bool scroll, fullBleed;
  final Widget? footer;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final margin = GlossSpacing.pageMargin(MediaQuery.sizeOf(context).width);
    final widest = GlossSpacing.pageMeasure + 2 * margin;
    return WidePage(
      widest: widest,
      builder: (_, beside, width) => Column(
        children: [
          Expanded(
            child: GlossScreen(
              topBar: switch (topBar) {
                final bar? => WideBar(
                  beside: beside.start == 0
                      ? EdgeInsetsDirectional.zero
                      : beside,
                  strip: const GlossTopBar(title: SizedBox.shrink()),
                  child: bar,
                ),
                null => null,
              },
              scroll: scroll,
              fullBleed: fullBleed,
              footer: beside.start > 0 ? null : footer,
              body: beside.start == 0 || fullBleed
                  ? body
                  : Padding(
                      // The screen's own column is wider, and in the middle too.
                      padding: EdgeInsets.symmetric(
                        horizontal: math.max(
                          0,
                          (math.min(widest, beside.horizontal + width) -
                                  width) /
                              2,
                        ),
                      ),
                      child: body,
                    ),
            ),
          ),
          // The screen's own foot ends where its widest page does.
          if (footer case final foot? when beside.start > 0)
            RawToasterKeepClear(
              child: ColoredBox(
                color: GlossTheme.of(context).colors.page,
                child: Column(
                  children: [
                    const GlossDivider(),
                    Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        beside.start + margin,
                        GlossSpacing.medium,
                        beside.end + margin,
                        GlossSpacing.medium,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        heightFactor: 1,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 360),
                          child: foot,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
