part of '../stint_studio.dart';

extension _Look on BuildContext {
  /// The app round the page, as Studio has it.
  _WorkspaceState get desk => host as _WorkspaceState;
}

/// The studio's desk: the transport across the top with the task that runs, the
/// session's places and tracks at the start, and the page beside them.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _DeskKit();

  /// The shell keeps its pages when the transport comes over it or goes.
  final shell = GlobalKey();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey(), timeTabs = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  @override
  List<Widget> get ownDisplay => [
    SettingLine(
      w.density,
      kit.pick<bool>(
        context,
        label: w.density,
        value: c.settings.compact,
        options: [(false, w.standard), (true, w.compact)],
        onChanged: (v) => c.settings.update(() => c.settings.compact = v),
      ),
    ),
  ];

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showStudioCommandPalette(
      context,
      hint: w.searchOrAsk,
      commands: [
        for (final command in commands)
          rack.StudioCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// The session stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _sideFrom;
  static const _sideFrom = 1024.0;

  /// The transport has the way to Search; a phone's pages have it in their bars.
  @override
  Widget? get searchAct => context.isPhone ? searchKey(context) : null;

  Widget searchKey(BuildContext context) {
    const sign = Icon(LucideIcons.search);
    if (context.isPhone) {
      return StudioIconButton(
        icon: sign,
        tooltip: w.searchOrAsk,
        onPressed: openSearch,
      );
    }
    final keys = stintShortcut(context, LogicalKeyboardKey.keyK);
    final name = stintSearchTip(context, w, keys: keys);
    return beside
        ? StudioTooltip(
            message: w.searchOrAsk,
            child: StudioButton(
              Text(
                keys,
                textDirection: TextDirection.ltr,
                semanticsLabel: name,
              ),
              icon: sign,
              onPressed: openSearch,
            ),
          )
        : StudioIconButton(icon: sign, tooltip: name, onPressed: openSearch);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return _Metal(
          child: SafeArea(
            child: Center(
              child: StudioStatusView(
                title: Text(w.signedOut),
                actionLabel: Text(w.returnToStudio),
                onAction: () => c.signIn(true),
              ),
            ),
          ),
        );
      }
      final bar = context.isPhone;
      final mode = bar
          ? RawNavigationMode.bar
          : beside
          ? RawNavigationMode.sidebar
          : RawNavigationMode.rail;
      final places = [...Place.tabs, if (!bar) Place.settings];
      final page = Semantics(
        container: true,
        explicitChildNodes: true,
        child: StintPane.body(
          centred: true,
          child: switch (c.place) {
            Place.today => today(),
            Place.tasks => TasksPlace(host: this),
            Place.projects => roomsPlace(this, overview: overview),
            // It is built like Today, and a page of its own.
            Place.time => KeyedSubtree(
              key: const ValueKey(Place.time),
              child: time(),
            ),
            Place.settings => SettingsPage(told: told),
            _ => chatsPlace(this),
          },
        ),
      );
      final desk = RawAdaptiveShell(
        key: shell,
        mode: mode,
        showNavigation: !bar || !opened,
        selectedIndex: places.indexOf(bar ? c.place.inBar : c.place),
        onDestinationSelected: (i) => go(places[i]),
        destinations: [
          for (final place in places)
            RawNavigationDestination(
              // What the lamp stands for is said.
              label: [
                w.nameOf(place),
                if (waitingIn(place) > 0) waitingWords(place),
              ].join(w.listSeparator),
              icon: kit.sign(signOfPlace(place)),
              data: place,
            ),
        ],
        destinationBuilder: (context, destination, details) => _PlaceKey(
          destination.data! as Place,
          states: details.states,
          rail: !bar,
        ),
        navigationBuilder: (context, navigation) => switch (mode) {
          RawNavigationMode.sidebar => const _Session(),
          _ => _PlaceBank(keys: navigation.destinations, rail: !bar),
        },
        body: page,
      );
      return StudioTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            StudioTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: bar
            ? desk
            : Column(
                children: [
                  const _Console(),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: desk,
                    ),
                  ),
                ],
              ),
      );
    },
  );
}
