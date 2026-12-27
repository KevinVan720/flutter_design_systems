part of '../stint_frosted.dart';

const _placeIcons = {
  Place.today: LucideIcons.sunMedium,
  Place.tasks: LucideIcons.listChecks,
  Place.projects: LucideIcons.folderKanban,
  Place.time: LucideIcons.clock3,
  Place.chats: LucideIcons.messagesSquare,
  Place.settings: LucideIcons.settings,
};
const _projectIcons = [
  LucideIcons.panelsTopLeft,
  LucideIcons.bookOpen,
  LucideIcons.shapes,
  LucideIcons.signpost,
  LucideIcons.printer,
];

class _WorkspaceState extends State<_Workspace> {
  StintController get c => widget.c;
  StintWords get w => c.words;
  FrostedThemeData get glass => context.frostedTheme;
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();
  final chatNavigator = GlobalKey<NavigatorState>();
  final settingsNavigator = GlobalKey<NavigatorState>();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();

  /// The same for Board and List.
  final taskViews = GlobalKey();
  late final budget = BudgetText(c);
  bool asking = false;

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// The stage Tasks shows on a phone.
  Stage stage = Stage.todo;

  /// The view each project's room was left in: a task opened from it leads
  /// back there.
  final roomViews = <String, _RoomTab>{};

  /// The agent whose page opens with what it may do, rather than the talk.
  String? about;

  /// What Settings tells Maya of, by its line.
  final told = {0, 1, 2};
  void tell(int notice, {required bool on}) =>
      setState(() => on ? told.add(notice) : told.remove(notice));

  // The task Today's stopped timer would start, once the reader chooses one.
  String? queued;
  void queue(String id) => setState(() => queued = id);
  @override
  void dispose() {
    search.dispose();
    budget.dispose();
    super.dispose();
  }

  String shortcut(LogicalKeyboardKey key) {
    final platform = defaultTargetPlatform;
    final apple =
        platform == TargetPlatform.macOS || platform == TargetPlatform.iOS;
    return rawShortcutLabel(
      context,
      SingleActivator(key, meta: apple, control: !apple),
      appleSymbols: false,
    );
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    // A task there already keeps its changes by itself; what can't be kept,
    // an empty title, goes back to what it was.
    if (!c.draft!.isNew) {
      if (c.draft!.errors(w).isEmpty) c.saveTask();
      return true;
    }
    if (asking) return false;
    asking = true;
    try {
      final choice = await showFrostedDialog<bool>(
        context,
        builder: (ctx) => FrostedDialog(
          title: Text(w.dirty),
          message: Text(w.leaveMessage),
          actions: [
            FrostedButton(
              onPressed: () => Navigator.pop(ctx, true),
              expand: true,
              child: Text(w.save),
            ),
            // Discard throws the edits away: the danger-tinted glass.
            FrostedButton.destructive(
              onPressed: () => Navigator.pop(ctx, false),
              expand: true,
              child: Text(w.discard),
            ),
            FrostedButton.glass(
              onPressed: () => Navigator.pop(ctx),
              expand: true,
              child: Text(w.cancel),
            ),
          ],
        ),
      );
      return mounted && choice != null && (!choice || c.saveTask());
    } finally {
      asking = false;
    }
  }

  Future<void> go(Place p) async {
    if (!await mayLeave() || !mounted) return;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(p);
  }

  /// The project whose room the open task was opened from: closed, it leads
  /// back there.
  String? cameFrom;

  Future<void> open(Task task, {String? from}) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      cameFrom = from;
      c.openTask(task);
    }
  }

  /// Leaves the open task for the page it was opened from.
  void leaveTask() {
    final from = cameFrom;
    cameFrom = null;
    from == null ? c.openTask(null) : c.showProject(from);
  }

  void save() {
    if (c.signedIn && c.draft?.dirty == true && c.saveTask()) {
      releaseSaveFocus();
      FrostedToast.show(context, Text(w.saved));
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  /// Search: the agents' offers, then everything there is to open or to do.
  Future<void> commands() async {
    if (!c.signedIn || asking || c.tourStep != null) return;
    final crew = c.crew;
    await FrostedCommand.show(
      context,
      commands: [
        if (c.draft != null) RawCommand(label: w.save, onPressed: save),
        for (final agent in agents)
          for (final thing in agent.good)
            RawCommand(
              label: w.text(thing.$2),
              group: w.askAnAgent,
              keywords: [agent.name, w.text(agent.job)],
              leading: _Face(agent.id, size: 22),
              onPressed: () async {
                if (!await mayLeave() || !mounted) return;
                c.navigate(Place.chats);
                crew.askFor(agent, thing);
              },
            ),
        for (final (icon, label, act) in [
          (LucideIcons.messageSquare, w.newChat, newChat),
          (LucideIcons.folderPlus, w.newProject, newProject),
          (LucideIcons.listChecks, w.newTask, create),
          (LucideIcons.clock3, w.addEntry, addTime),
        ])
          RawCommand(
            label: label,
            group: w.startNew,
            leading: Icon(icon),
            onPressed: act,
          ),
        for (final place in [...Place.tabs, Place.settings])
          RawCommand(
            label: w.nameOf(place),
            group: w.goTo,
            leading: Icon(_placeIcons[place]),
            onPressed: () => go(place),
          ),
        for (final project in c.projects)
          RawCommand(
            label: c.projectName(project.id),
            group: w.projects,
            leading: Builder(
              builder: (context) => Icon(_signOf(context, project.id).$1),
            ),
            onPressed: () => openRoom(project.id),
          ),
        for (final talk in crew.chats)
          RawCommand(
            label: crew.titleOf(talk),
            group: w.nameOf(Place.chats),
            leading: _TalkFace(talk, size: 22),
            onPressed: () => openTalk(talk.id),
          ),
        for (final task in c.openTasks)
          RawCommand(
            label: w.text(task.title),
            group: w.tasks,
            keywords: [task.id, c.projectName(task.project)],
            leading: const Icon(LucideIcons.circleDashed),
            onPressed: () => open(task),
          ),
        for (final look in [Appearance.light, Appearance.dark])
          RawCommand(
            label: w.appearanceName(look),
            group: w.appearance,
            leading: Icon(
              look == Appearance.dark ? LucideIcons.moon : LucideIcons.sun,
            ),
            onPressed: () =>
                c.settings.update(() => c.settings.appearance = look),
          ),
        RawCommand(
          label: w.takeTour,
          group: w.about,
          leading: const Icon(LucideIcons.signpost),
          onPressed: takeTour,
        ),
      ],
      hintText: w.searchOrAsk,
    );
  }

  /// Whether the side list with its search stands beside the page.
  bool get beside => FrostedBreakpoints.isWide(context);

  /// Search, for a page without the side list. A phone has no keyboard to
  /// press K on.
  Widget get command => _IconAct(
    icon: LucideIcons.search,
    label: MediaQuery.sizeOf(context).width < 600
        ? w.search
        : '${w.search}${w.dot}${shortcut(LogicalKeyboardKey.keyK)}',
    act: commands,
  );
  Widget data(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.error => FrostedErrorState(
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      onRetry: c.refresh,
    ),
    DataState.loading => Semantics(
      container: true,
      label: w.loading,
      liveRegion: true,
      child: const FrostedCard(child: FrostedSkeleton.text(lines: 4)),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c.crew,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return FrostedScaffold(
          topBar: FrostedAppBar.none,
          body: FrostedEmptyState(
            title: Text(w.signedOut),
            actionLabel: Text(w.returnToStudio),
            onAction: () => c.signIn(true),
          ),
        );
      }
      final width = MediaQuery.sizeOf(ctx).width;
      final mode = width < 600
          ? RawNavigationMode.bar
          : width < 1024
          ? RawNavigationMode.rail
          : RawNavigationMode.sidebar;
      final bar = mode == RawNavigationMode.bar,
          rail = mode == RawNavigationMode.rail;
      final places = [...Place.tabs, if (!bar) Place.settings];
      final theme = glass, colors = theme.colorScheme;
      final pane = StintPane.body(
        child: switch (c.place) {
          Place.today => today(),
          Place.tasks => tasks(),
          Place.projects => projectsPlace(),
          Place.time => time(),
          Place.chats => chatsPlace(),
          Place.settings => settings(),
        },
      );
      return FrostedTour(
        steps: [
          for (final (i, (spot, side)) in [
            // Beside it on a wide window, where it is as high as the page.
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            FrostedTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              body: w.tourSteps[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const FrostedBackdropView(),
            RawAdaptiveShell(
              mode: mode,
              selectedIndex: places.indexOf(bar ? c.place.inBar : c.place),
              showNavigation: !bar || !opened,
              onDestinationSelected: (i) => go(places[i]),
              destinations: [
                for (final p in places)
                  RawNavigationDestination(
                    label: w.nameOf(p),
                    icon: Icon(_placeIcons[p]),
                  ),
              ],
              destinationBuilder: (ctx, d, state) {
                final selected = state.states.contains(WidgetState.selected);
                final ink = selected
                        ? colors.textPrimary
                        : colors.textSecondary,
                    focus = state.states.contains(WidgetState.focused);
                final news = newAt(places[state.index]);
                // A dot is enough here: the page says what and how many.
                final icon = FrostedBadge.dot(
                  isLabelVisible: news > 0,
                  label: w.unreadCount(news),
                  child: IconTheme(
                    data: IconThemeData(size: bar ? 19 : 21, color: ink),
                    child: d.icon,
                  ),
                );
                final label = StintTitle(
                  d.label,
                  alignment: bar
                      ? Alignment.center
                      : AlignmentDirectional.centerStart,
                  style:
                      (bar
                              ? theme.textTheme.labelMedium
                              : theme.textTheme.bodyMedium)
                          .copyWith(
                            color: ink,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                );
                final face = Container(
                  key: ValueKey(places[state.index]),
                  constraints: BoxConstraints(minHeight: bar ? 52 : 46),
                  padding: EdgeInsets.symmetric(
                    horizontal: bar
                        ? 1
                        : rail
                        ? 7
                        : 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.glass.navCurrent
                        : state.states.contains(WidgetState.hovered)
                        ? theme.glass.tint
                        : null,
                    borderRadius: BorderRadius.circular(bar ? 16 : 24),
                    border: Border.all(
                      color: focus
                          ? colors.textPrimary
                          : selected
                          ? theme.glass.rim
                          : const Color(0x00000000),
                      width: focus ? 2 : 1,
                    ),
                  ),
                  child: bar
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Center(child: icon),
                            label,
                          ],
                        )
                      : rail
                      ? Center(child: icon)
                      : Row(
                          spacing: 10,
                          children: [
                            icon,
                            Expanded(child: label),
                          ],
                        ),
                );
                return rail
                    ? FrostedTooltip(message: d.label, child: face)
                    : face;
              },
              navigationBuilder: (ctx, n) {
                if (bar) {
                  return SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: theme.glass.fill,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: theme.glass.rim),
                          boxShadow: theme.shadows.raised,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(3),
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: 2,
                              children: [
                                for (final (i, p) in places.indexed)
                                  Expanded(
                                    flex:
                                        (TextPainter.computeWidth(
                                                  text: TextSpan(
                                                    text: w.nameOf(p),
                                                    style: theme
                                                        .textTheme
                                                        .labelMedium
                                                        .copyWith(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                  ),
                                                  textDirection:
                                                      Directionality.of(ctx),
                                                  textScaler:
                                                      MediaQuery.textScalerOf(
                                                        ctx,
                                                      ),
                                                ) +
                                                16)
                                            .ceil(),
                                    child: n.destinations[i],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }
                if (!rail) return const _SideList();
                return Container(
                  width: 76,
                  color: theme.glass.sidebar,
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 26),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 5,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        // On the page title's line: the bar's row stands 32
                        // down, as tall as its 44 acts.
                        child: StintSideName(
                          middle: 32 + 44 / 2,
                          child: Builder(
                            builder: (anchor) => Center(
                              child: _IconAct(
                                icon: LucideIcons.plus,
                                label: w.startNew,
                                act: () => startNew(anchor),
                              ),
                            ),
                          ),
                        ),
                      ),
                      ...n.destinations,
                    ],
                  ),
                );
              },
              body: Semantics(container: true, child: pane),
            ),
          ],
        ),
      );
    },
  );

  /// Whether a page stands over its place's list.
  bool get opened => switch (c.place) {
    Place.tasks => c.draft != null,
    Place.projects => c.openedProject != null,
    Place.chats => c.openedChat != null,
    Place.settings => true,
    _ => false,
  };

  /// How much is new in a place: questions, or messages.
  int newAt(Place place) => switch (place) {
    Place.today => c.crew.needs.length,
    Place.projects => c.crew.rooms.values.fold(0, (n, t) => n + t.unread),
    Place.chats => c.crew.chats.fold(0, (n, t) => n + t.unread),
    _ => 0,
  };

  /// A place whose list opens pages. Beside the side list, which holds the
  /// same names, the opened page stands in the place itself; elsewhere it
  /// comes in over the list, and a finger from the edge takes it out again.
  Widget _opens({
    required GlobalKey<NavigatorState> navigator,
    required String? Function() opened,
    required VoidCallback close,
    required Widget Function() list,
    required Widget Function(String id, VoidCallback? back) page,
  }) {
    if (beside) {
      return switch (opened()) {
        final id? => KeyedSubtree(key: ValueKey(id), child: page(id, null)),
        null => list(),
      };
    }
    return NavigatorPopHandler<void>(
      onPopWithResult: (_) => navigator.currentState?.maybePop(),
      child: Semantics(
        explicitChildNodes: true,
        child: Navigator(
          key: navigator,
          onGenerateRoute: (_) => PageRouteBuilder<void>(
            transitionDuration: Duration.zero,
            reverseTransitionDuration: Duration.zero,
            pageBuilder: (_, _, _) => ListenableBuilder(
              listenable: c.crew,
              builder: (_, _) => RawListDetail<bool>(
                sideBySide: false,
                selectedItem: opened() == null ? null : true,
                onSelectedItemChanged: (open) {
                  if (open == null) close();
                },
                listBuilder: (_) => list(),
                detailRouteBuilder: (builder) =>
                    FrostedPageRoute<void>(builder: builder),
                detailBuilder: (_, _) => _OpenedPage(
                  crew: c.crew,
                  opened: opened,
                  builder: (id) => page(id, close),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A page: [footer] on the footer's glass.
  Widget page(
    String title,
    Widget body, {
    String? caption,
    Widget? leading,
    List<Widget>? actions,
    Widget? footer,
  }) => _Page(
    footer: footer,
    topBar: title == w.greeting
        ? FrostedAppBar.greeting(
            // Large type gives the reader's name a line of its own.
            title: Text(title, maxLines: 4),
            subtitle: stintText(caption),
            actions: actions ?? [if (!beside) command],
          )
        : FrostedAppBar(
            title: Text(title),
            leading: leading,
            caption: stintText(caption),
            actions: actions ?? [if (!beside) command],
          ),
    body: Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1140),
        child: body,
      ),
    ),
  );
  int projectIndex(String id) =>
      c.crew.signOf(id)?.hue ??
      math.max(0, projects.indexWhere((p) => p.id == id));

  Widget projectMark(String id) => _ProjectMark(id, small: true);
}

/// The page opened over its place's list. While it leaves it still shows what
/// it showed.
class _OpenedPage extends StatefulWidget {
  const _OpenedPage({
    required this.crew,
    required this.opened,
    required this.builder,
  });
  final StintCrew crew;
  final String? Function() opened;
  final Widget Function(String id) builder;

  @override
  State<_OpenedPage> createState() => _OpenedPageState();
}

class _OpenedPageState extends State<_OpenedPage> {
  String? id;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.crew,
    builder: (_, _) {
      id = widget.opened() ?? id;
      return switch (id) {
        final id? => KeyedSubtree(key: ValueKey(id), child: widget.builder(id)),
        null => const SizedBox.shrink(),
      };
    },
  );
}

class _RecordRow extends StatelessWidget {
  const _RecordRow({
    super.key,
    required this.title,
    required this.meta,
    required this.leading,
    this.end,
    this.selected = false,
    this.onPressed,
    this.onHold,
    this.action,
  });
  final String title, meta;
  final Widget leading;

  /// A control on the row's end: its menu.
  final Widget? action;

  /// The figure at the row's end, or under its words in large type: an
  /// entry's length.
  final String? end;
  final bool selected;
  final VoidCallback? onPressed;

  /// What a long press does for a screen reader, whose finger can't carry the
  /// row.
  final VoidCallback? onHold;
  @override
  Widget build(BuildContext context) {
    final folds = MediaQuery.textScalerOf(context).scale(1) >= 1.6;
    return FrostedListTile(
      title: Text(title),
      // Large type wraps the line rather than lose its date.
      meta: Text([meta, if (folds) ?end].join('\n'), maxLines: 5),
      // Part of the row to a screen reader, as its words are.
      leading: Semantics(onLongPress: onHold, child: leading),
      trailing: end == null || folds
          ? null
          : Text(end!, style: FrostedTheme.of(context).textTheme.bodyMedium),
      action: action,
      selected: selected,
      titleLines: 8,
      onPressed: onPressed,
    );
  }
}

class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.size = FrostedIconButtonSize.regular,
  });
  final FrostedIconButtonSize size;
  final IconData icon;
  final String label;
  final VoidCallback? act;
  @override
  Widget build(BuildContext context) {
    return FrostedTooltip(
      message: label,
      child: FrostedIconButton(
        Icon(icon),
        semanticLabel: label,
        onPressed: act,
        size: size,
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.items, {this.primaryLast = false});
  final List<(String, VoidCallback)> items;
  final bool primaryLast;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (ctx, b) {
      final style = ctx.frostedTheme.textTheme.labelLarge;
      final share = (b.maxWidth - 8 * (items.length - 1)) / items.length;
      final stack = items.any(
        (a) =>
            TextPainter.computeWidth(
                  text: TextSpan(text: a.$1, style: style),
                  textDirection: Directionality.of(ctx),
                  textScaler: MediaQuery.textScalerOf(ctx),
                ) +
                40 >
            share,
      );
      // Buttons share a narrow line whole; in a share wider than Frosted
      // draws a button (320), each keeps its own width, from the start.
      final wide = !primaryLast && share > 320;
      final acts = [
        for (final (i, a) in items.indexed)
          if (primaryLast && i == items.length - 1)
            FrostedButton(onPressed: a.$2, expand: true, child: Text(a.$1))
          else
            FrostedButton.glass(
              onPressed: a.$2,
              expand: !wide,
              child: Text(a.$1),
            ),
      ];
      if (stack) {
        return Column(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: acts,
        );
      }
      return wide
          ? Wrap(spacing: 8, runSpacing: 8, children: acts)
          : Row(
              spacing: 8,
              children: [for (final act in acts) Expanded(child: act)],
            );
    },
  );
}

/// One of Stint's pages on Frosted's scaffold: in a wide window in the middle
/// of its room, its bar and its foot with it.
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
    builder: (context, beside, _) => FrostedScaffold(
      lights: true,
      topBar: topBar,
      scroll: scroll,
      padding: beside.horizontal == 0
          ? null
          : FrostedInsets.screenWide.add(beside),
      footer: footer,
      body: body,
    ),
  );
}
