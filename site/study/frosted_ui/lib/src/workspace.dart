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

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.c;
  @override
  StudioKit get kit => const _FrostedKit();
  FrostedThemeData get glass => context.frostedTheme;

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  // The task Today's stopped timer would start, once the reader chooses one.
  String? queued;
  void queue(String id) => setState(() => queued = id);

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

  @override
  List<Widget> get ownDisplay => [
    SettingLine(
      w.density,
      _PickOne<FrostedDensity>(
        label: w.density,
        value: widget.density,
        options: [
          (FrostedDensity.compact, w.compact),
          (FrostedDensity.standard, w.standard),
          (FrostedDensity.comfortable, w.comfortable),
        ],
        onChanged: widget.chooseDensity,
      ),
    ),
  ];

  @override
  Future<void> addTime() async {
    final saved = await kit.sheet<bool>(
      context,
      title: w.addEntry,
      builder: (_) => [_Entry(c)],
    );
    if (mounted && saved == true) kit.notice(context, w.entrySaved);
  }

  /// Search: the agents' offers, then everything there is to open or to do.
  Future<void> commands() async {
    if (!c.signedIn || asking || c.tourStep != null) return;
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
        for (final (:sign, short: _, :name, :act) in beginnings)
          RawCommand(
            label: name,
            group: w.startNew,
            leading: kit.sign(sign),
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
            leading: TalkFace(talk, size: 22),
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

  /// The side list with its search stands beside the page.
  @override
  bool get beside => FrostedBreakpoints.isWide(context);

  // A phone has no keyboard to press K on.
  @override
  Widget? get searchAct => beside ? null : _command;
  Widget get _command => _IconAct(
    icon: LucideIcons.search,
    label: MediaQuery.sizeOf(context).width < 600
        ? w.search
        : '${w.search}${w.dot}${shortcut(LogicalKeyboardKey.keyK)}',
    act: commands,
  );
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
          Place.tasks => TasksPlace(host: this),
          Place.projects => projectsPlace(),
          Place.time => time(),
          Place.chats => chatsPlace(this),
          Place.settings => SettingsPage(told: told),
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
                    // What the dot stands for is said.
                    label: [
                      w.nameOf(p),
                      if (bar && waitingIn(p) > 0) _waiting(p),
                    ].join(w.listSeparator),
                    icon: Icon(_placeIcons[p]),
                  ),
              ],
              destinationBuilder: (ctx, d, state) {
                final selected = state.states.contains(WidgetState.selected);
                final ink = selected
                        ? colors.textPrimary
                        : colors.textSecondary,
                    focus = state.states.contains(WidgetState.focused);
                final waiting = waitingIn(places[state.index]);
                // A dot is enough here: the page says what and how many.
                final icon = FrostedBadge.dot(
                  isLabelVisible: waiting > 0,
                  label: _waiting(places[state.index]),
                  child: IconTheme(
                    data: IconThemeData(size: bar ? 19 : 21, color: ink),
                    child: d.icon,
                  ),
                );
                final label = StintTitle(
                  w.nameOf(places[state.index]),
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
                    ? FrostedTooltip(
                        message: w.nameOf(places[state.index]),
                        child: face,
                      )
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

  /// What waits in [place], in words.
  String _waiting(Place place) => place == Place.today
      ? w.questionCount(waitingIn(place))
      : w.unreadCount(waitingIn(place));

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
            actions: actions ?? [?searchAct],
          )
        : FrostedAppBar(
            title: Text(title),
            leading: leading,
            caption: stintText(caption),
            actions: actions ?? [?searchAct],
          ),
    body: _InTheMiddle(body),
  );
  int projectIndex(String id) =>
      c.crew.signOf(id)?.hue ??
      math.max(0, projects.indexWhere((p) => p.id == id));

  Widget projectMark(String id) => _ProjectMark(id, small: true);
}

class _IconAct extends StatelessWidget {
  const _IconAct({
    required this.icon,
    required this.label,
    required this.act,
    this.hint,
    this.size = FrostedIconButtonSize.regular,
  });
  final FrostedIconButtonSize size;
  final IconData icon;
  final String label;

  /// What stands beside it under a pointer, where that is not [label].
  final String? hint;
  final VoidCallback? act;
  @override
  Widget build(BuildContext context) {
    return FrostedTooltip(
      message: hint ?? label,
      child: FrostedIconButton(
        Icon(icon),
        semanticLabel: label,
        onPressed: act,
        size: size,
      ),
    );
  }
}

/// The two ways out of a form: beside each other, or where their words don't fit
/// under each other.
class _Ways extends StatelessWidget {
  const _Ways({required this.other, required this.main});
  final (String, VoidCallback) other, main;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final style = context.type.labelLarge;
      final stacked = [other, main].any(
        (way) =>
            TextPainter.computeWidth(
                  text: TextSpan(text: way.$1, style: style),
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                ) +
                40 >
            (box.maxWidth - 8) / 2,
      );
      final ways = [
        FrostedButton.glass(
          onPressed: other.$2,
          expand: true,
          child: Text(other.$1),
        ),
        FrostedButton(onPressed: main.$2, expand: true, child: Text(main.$1)),
      ];
      return stacked
          ? Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: ways,
            )
          : Row(
              spacing: 8,
              children: [for (final way in ways) Expanded(child: way)],
            );
    },
  );
}

/// A page's lines at a width that is easy to read, in the middle of the page.
class _InTheMiddle extends StatelessWidget {
  const _InTheMiddle(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 1140),
      child: child,
    ),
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
