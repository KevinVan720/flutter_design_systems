part of '../stint_ledger.dart';

extension _Look on BuildContext {
  /// The app round the page, as Ledger has it.
  _WorkspaceState get book => host as _WorkspaceState;
}

/// The studio's day book, lying open: its contents at the start, and beside them
/// a page, or two that face each other over the fold.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _LedgerKit();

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
    LedgerCommandPalette.show(
      context,
      hint: w.searchOrAsk,
      commands: [
        for (final command in commands)
          LedgerCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            leading: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// The contents stand beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= _sideFrom;
  static const _sideFrom = 1024.0;

  // A phone has no keyboard to press K on.
  @override
  Widget? get searchAct => beside
      ? null
      : _IconAct(
          icon: LucideIcons.search,
          label: context.isPhone
              ? w.searchOrAsk
              : '${w.searchOrAsk}${w.dot}${stintShortcut(context, LogicalKeyboardKey.keyK)}',
          act: openSearch,
        );

  /// A place's sign, with a mark where something waits.
  Widget _signOf(Place place) {
    final sign = kit.sign(signOfPlace(place));
    // How much, the page says.
    return waitingIn(place) == 0
        ? sign
        : ExcludeSemantics(child: LedgerBadge(child: sign));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return ColoredBox(
          color: context.ledgerTheme.background,
          child: Center(
            child: LedgerEmptyState(
              title: Text(w.signedOut),
              actionLabel: Text(w.returnToStudio),
              onActionPressed: () => c.signIn(true),
            ),
          ),
        );
      }
      final mode = context.isPhone
          ? RawNavigationMode.bar
          : beside
          ? RawNavigationMode.sidebar
          : RawNavigationMode.rail;
      final bar = mode == RawNavigationMode.bar;
      final places = [...Place.tabs, if (!bar) Place.settings];
      final at = places.indexOf(bar ? c.place.inBar : c.place);
      final items = [
        for (final place in places)
          LedgerNavItem(_signOf(place), w.nameOf(place)),
      ];
      void choose(int i) => go(places[i]);
      return LedgerTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.start : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            LedgerTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: RawAdaptiveShell(
          mode: mode,
          showNavigation: !bar || !opened,
          selectedIndex: at,
          onDestinationSelected: choose,
          destinations: [
            for (final (i, place) in places.indexed)
              RawNavigationDestination(
                // What the mark stands for is said.
                label: [
                  w.nameOf(place),
                  if (waitingIn(place) > 0) waitingWords(place),
                ].join(w.listSeparator),
                icon: items[i].icon,
              ),
          ],
          destinationBuilder: (context, _, details) => LedgerShellDestination(
            index: details.index,
            states: details.states,
          ),
          navigationBuilder: (context, navigation) => switch (mode) {
            RawNavigationMode.sidebar => const _Contents(),
            _ => LedgerShellDestinations(
              destinations: navigation.destinations,
              child: bar
                  ? LedgerNavBar(
                      items: items,
                      selectedIndex: at,
                      onDestinationSelected: choose,
                      raised: false,
                    )
                  : LedgerSideBar(
                      extended: false,
                      raised: false,
                      items: items,
                      selectedIndex: at,
                      onDestinationSelected: choose,
                      action: LedgerShellAction(
                        icon: const Icon(LucideIcons.plus),
                        label: w.startNew,
                        onPressed: startNew,
                      ),
                    ),
            ),
          },
          body: Semantics(
            container: true,
            explicitChildNodes: true,
            child: LedgerSideInset(
              inset: 0,
              beside: !bar,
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
            ),
          ),
        ),
      );
    },
  );
}
