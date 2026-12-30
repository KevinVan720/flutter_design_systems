part of '../stint_lacquer.dart';

extension _Look on BuildContext {
  /// The app round the page, as Art Deco has it.
  _WorkspaceState get desk => host as _WorkspaceState;
}

/// What the bars stand on: a ground of their own where the theme gives them one,
/// else the page's.
extension on LacquerThemeData {
  Color get headGround =>
      appBarStyle?.backgroundColor?.resolve(const {}) ?? colors.background;
  Color get placesGround =>
      navigationStyle?.backgroundColor?.resolve(const {}) ?? colors.background;
}

/// The front desk: the rack with its pigeon-holes, and the page beside it.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _DeskKit();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey(), timeTabs = GlobalKey();

  // The order in which the chats got their holes.
  final _holes = <String>[];

  /// The chats as they lie in the rack: each keeps its hole, whoever wrote last.
  List<Talk> get rack {
    final chats = {for (final talk in crew.chats) talk.id: talk};
    _holes
      ..removeWhere((id) => !chats.containsKey(id))
      ..addAll(chats.keys.where((id) => !_holes.contains(id)).toList());
    return [for (final id in _holes) chats[id]!];
  }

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
    showLacquerCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          LacquerCommand(
            label: Text(command.label),
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// The rack stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _sideFrom;
  static const _sideFrom = 1024.0;

  /// The rack has the way to Search; without it, a page has it in its head.
  @override
  Widget? get searchAct => beside
      ? null
      : LacquerTooltip(
          message: w.searchOrAsk,
          child: LacquerIconButton(
            icon: const Icon(LucideIcons.search),
            semanticLabel: w.searchOrAsk,
            onPressed: openSearch,
          ),
        );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return ColoredBox(
          color: context.lacquerTheme.colors.background,
          child: SafeArea(
            child: Center(
              child: LacquerStatusView(
                status: LacquerStatus.empty,
                title: Text(w.signedOut),
                actions: [
                  LacquerButton.primary(
                    onPressed: () => c.signIn(true),
                    child: Text(w.returnToStudio),
                  ),
                ],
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
        mode: mode,
        showNavigation: !bar || !opened,
        selectedIndex: places.indexOf(bar ? c.place.inBar : c.place),
        onDestinationSelected: (i) => go(places[i]),
        destinations: [
          for (final place in places)
            RawNavigationDestination(
              // What the count stands for is said.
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
          named: bar,
        ),
        navigationBuilder: (context, navigation) => switch (mode) {
          RawNavigationMode.sidebar => const _Rack(),
          _ => _PlaceKeys(keys: navigation.destinations, rail: !bar),
        },
        body: page,
      );
      return LacquerTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            LacquerTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: desk,
      );
    },
  );
}
