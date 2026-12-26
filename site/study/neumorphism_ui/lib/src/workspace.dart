part of '../stint_neumorphism.dart';

const _destinations = [
  LucideIcons.sun,
  LucideIcons.listChecks,
  LucideIcons.folderKanban,
  LucideIcons.clock3,
  LucideIcons.sparkles,
  LucideIcons.settings2,
];

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => NeumorphicToaster(child: pane));
  StintController get c => widget.model;
  StintWords get w => c.words;
  NeumorphicThemeData get plaster => NeumorphicTheme.of(context);
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, RawTreeController<String>.new);
  late final budget = BudgetText(c);
  final search = TextEditingController();
  bool asking = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();
  // The task Today's stopped timer would start, once the reader chooses one.
  String? queued;
  void queue(String id) => setState(() => queued = id);

  /// [key] held with the platform's shortcut key: "⌘ S" on macOS and iOS,
  /// "Ctrl+S" elsewhere.
  String shortcut(LogicalKeyboardKey key) => stintShortcut(context, key);

  @override
  void dispose() {
    search.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (asking) return false;
    asking = true;
    try {
      final save = await showNeumorphicDialog<bool>(
        context,
        builder: (sheet) => NeumorphicDialog(
          title: Text(w.dirty),
          message: Text(w.leaveMessage),
          actions: [
            NeumorphicButton.text(
              child: Text(w.cancel),
              onPressed: () => Navigator.pop(sheet),
            ),
            // Discard throws the edits away: the warning mark.
            NeumorphicButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(sheet, false),
              child: Text(w.discard),
            ),
            NeumorphicButton.filled(
              child: Text(w.save),
              onPressed: () => Navigator.pop(sheet, true),
            ),
          ],
        ),
      );
      return mounted && save != null && (!save || c.saveTask());
    } finally {
      asking = false;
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

  Future<void> open(Task t) async {
    if (c.draft?.task.id != t.id && await mayLeave() && mounted) c.openTask(t);
  }

  void save() {
    if (c.signedIn && c.draft?.dirty == true && c.saveTask()) {
      releaseSaveFocus();
      showNeumorphicSnackBar(notices.forDetail(context), message: w.saved);
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || asking || c.tourStep != null) return;
    showNeumorphicCommand(
      context,
      hint: w.findCommand,
      commands: [
        for (final p in Place.values)
          RawCommand(
            label: w.place(p),
            data: _destinations[p.index],
            onPressed: () => go(p),
          ),
        RawCommand(
          label: w.addEntry,
          data: LucideIcons.plus,
          onPressed: addTime,
        ),
        RawCommand(
          label: w.takeTour,
          data: LucideIcons.circleQuestionMark,
          onPressed: takeTour,
        ),
        if (c.draft != null)
          RawCommand(
            label: w.save,
            shortcut: shortcut(LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// Whether the places stand in a bar at the window's foot, as on a phone.
  bool get onBar => MediaQuery.sizeOf(context).width < 660;

  // A phone has no keyboard to press K on: the key shows the look's search
  // glyph there, as the palette searches the app's commands.
  Widget get command {
    final phone = MediaQuery.sizeOf(context).width < 600;
    return NeumorphicTooltip(
      message: phone ? w.commands : shortcut(LogicalKeyboardKey.keyK),
      child: NeumorphicIconButton(
        Icon(phone ? LucideIcons.search : LucideIcons.command),
        semanticLabel: w.commands,
        onPressed: palette,
      ),
    );
  }

  Widget data(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => NeumorphicErrorState(
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      retryLabel: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
      onRetry: c.refresh,
    ),
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: const NeumorphicCard(
        children: [
          NeumorphicSkeleton.row(),
          NeumorphicSkeleton.row(),
          NeumorphicSkeleton.row(),
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return NeumorphicScaffold(
          body: NeumorphicCard(
            title: Text(w.signedOut),
            children: [
              NeumorphicButton.filled(
                child: Text(w.returnToStudio),
                onPressed: () => c.signIn(true),
              ),
            ],
          ),
        );
      }
      final width = MediaQuery.sizeOf(ctx).width;
      // A phone's bar has room for five: Settings opens from Today there.
      final places = onBar ? Place.bar : Place.values;
      return NeumorphicTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            NeumorphicTourStep(
              target: spot,
              side: side,
              title: w.tour[i].$1,
              description: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: ColoredBox(
          color: plaster.colors.background,
          child: RawAdaptiveShell(
            mode: onBar
                ? RawNavigationMode.bar
                : width < 1040
                ? RawNavigationMode.rail
                : RawNavigationMode.sidebar,
            showNavigation: c.draft == null && c.openedProject == null,
            destinations: [
              for (final p in places)
                RawNavigationDestination(
                  label: w.place(p),
                  icon: Icon(_destinations[p.index]),
                ),
            ],
            selectedIndex: places.indexOf(onBar ? c.place.inBar : c.place),
            onDestinationSelected: (i) => go(places[i]),
            destinationBuilder: (ctx, d, state) {
              final side = state.mode == RawNavigationMode.sidebar,
                  rail = state.mode == RawNavigationMode.rail;
              final selected = state.states.contains(WidgetState.selected),
                  focused = state.states.contains(WidgetState.focused);
              final ink = selected
                  ? plaster.colors.accentText
                  : plaster.colors.text;
              final icon = IconTheme(
                data: IconThemeData(size: 20, color: ink),
                child: d.icon,
              );
              final name = StintTitle(
                d.label,
                alignment: side
                    ? AlignmentDirectional.centerStart
                    : Alignment.center,
                style: (side ? plaster.textTheme.body : plaster.textTheme.micro)
                    .copyWith(color: ink),
              );
              final inside = ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: side ? 13 : 2,
                    vertical: 7,
                  ),
                  child: side
                      ? Row(
                          spacing: 12,
                          children: [
                            icon,
                            Expanded(child: name),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: 3,
                          children: [icon, if (!rail) name],
                        ),
                ),
              );
              final face =
                  focused ||
                      selected ||
                      state.states.contains(WidgetState.pressed)
                  ? NeumorphicSurface(
                      cast: focused
                          ? NeumorphicSurfaceLevel.part
                          : NeumorphicSurfaceLevel.groove,
                      states: state.states,
                      radius: 12,
                      child: inside,
                    )
                  : inside;
              return rail
                  ? NeumorphicTooltip(message: d.label, child: face)
                  : face;
            },
            navigationBuilder: (ctx, nav) {
              if (nav.mode == RawNavigationMode.bar) {
                return NeumorphicSlab(
                  style: (plaster.relief.intensity ?? 1) < 0.5
                      ? const NeumorphicStyle(
                          shape: WidgetStatePropertyAll(_WallBorder.foot()),
                        )
                      : null,
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        for (final (i, p) in places.indexed)
                          Expanded(
                            flex:
                                (TextPainter.computeWidth(
                                          text: TextSpan(
                                            text: w.place(p),
                                            style: plaster.textTheme.micro,
                                          ),
                                          textDirection: Directionality.of(ctx),
                                          textScaler: MediaQuery.textScalerOf(
                                            ctx,
                                          ),
                                        ) +
                                        18)
                                    .ceil(),
                            child: nav.destinations[i],
                          ),
                      ],
                    ),
                  ),
                );
              }
              final full = nav.mode == RawNavigationMode.sidebar;
              return SizedBox(
                width: full ? 238 : 76,
                // Square, flush with the window, as Neumorphism's own
                // sidebar stands, part of the wall: its round corner showed
                // its shade beside it, cut where the page starts.
                child: NeumorphicSlab(
                  style: NeumorphicStyle(
                    shape: WidgetStatePropertyAll(
                      (plaster.relief.intensity ?? 1) < 0.5
                          ? const _WallBorder.side()
                          : const NeumorphicRoundedBorder(radius: 0),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 18),
                  child: SafeArea(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        // On the page title's line: the title stands 40
                        // down, 52 tall.
                        if (full)
                          const Padding(
                            padding: EdgeInsetsDirectional.only(
                              start: 10,
                              bottom: 18,
                            ),
                            child: StintSideName(
                              middle: 40 + 52 / 2,
                              child: NeumorphicBrandRow(
                                name: Text('Stint'),
                                mark: Icon(LucideIcons.layers),
                              ),
                            ),
                          )
                        else
                          const Padding(
                            padding: EdgeInsets.only(bottom: 18),
                            child: StintSideName(
                              middle: 40 + 52 / 2,
                              child: Icon(LucideIcons.layers),
                            ),
                          ),
                        ...nav.destinations,
                      ],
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
        ),
      );
    },
  );
}

/// The outline of a slab flush with the window, past the window on every side but the page's: a line round it shows
/// there alone.
class _WallBorder extends RoundedRectangleBorder {
  /// A sidebar's: the line stands at its end.
  const _WallBorder.side() : _foot = false;

  /// A bar's at the window's foot: the line runs over it, round at the corners as the bar is.
  const _WallBorder.foot() : _foot = true;

  final bool _foot;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    if (_foot) {
      return Path()..addRRect(
        RRect.fromLTRBR(
          rect.left - 2,
          rect.top,
          rect.right + 2,
          rect.bottom + 24,
          const Radius.circular(20),
        ),
      );
    }
    final rtl = textDirection == TextDirection.rtl;
    return Path()..addRect(
      Rect.fromLTRB(
        rtl ? rect.left : rect.left - 2,
        rect.top - 2,
        rtl ? rect.right + 2 : rect.right,
        rect.bottom + 2,
      ),
    );
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);
}

/// One of Stint's pages on Neumorphism's scaffold: in a wide window in the
/// middle of its room, its bar and its foot with it.
class _Page extends StatelessWidget {
  const _Page({
    this.topBar,
    this.scroll = true,
    this.footer,
    required this.body,
  });
  final Widget? topBar;
  final bool scroll;
  final Widget? footer;
  final Widget body;

  @override
  Widget build(BuildContext context) => WidePage(
    widest: neumorphicPageMaxWidth,
    builder: (_, beside, width) => NeumorphicScaffold(
      // Over a page that doesn't scroll the scaffold's bar keeps to no measure.
      topBar: switch (topBar) {
        final bar? when !scroll => Padding(
          padding: beside.start == 0 ? EdgeInsets.zero : beside,
          child: bar,
        ),
        final bar => bar,
      },
      scroll: scroll,
      maxWidth: beside.start == 0 ? neumorphicPageMaxWidth : width,
      footer: footer,
      body: body,
    ),
  );
}
