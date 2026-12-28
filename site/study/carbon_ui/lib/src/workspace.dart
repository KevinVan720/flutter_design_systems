part of '../stint_carbon.dart';

extension _Look on BuildContext {
  /// The app round the page, as Carbon has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  CarbonThemeData get look => CarbonTheme.of(this);
  CarbonColors get colors => look.colors;
  CarbonTextTheme get type => look.textTheme;
}

/// Stint is a console. One dark header stands over everything, the way to every
/// project and chat down its side, and all work, a person's or an agent's, is
/// rows of a table whose state says who has to act.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _CarbonKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  double get _width => MediaQuery.sizeOf(context).width;

  /// Whether the window is a phone's: one page, the places at its foot.
  bool get phone => _width < 600;

  /// Whether there is room for the side navigation beside a page, from Carbon's
  /// large breakpoint on.
  bool get wide => _width >= 1056;

  bool _folded = false;
  bool get folded => _folded;

  void fold(bool next) => setState(() => _folded = next);

  /// Whether the projects and the chats stand beside the page.
  @override
  bool get beside => wide && !_folded;

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showCarbonCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          CarbonCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            shortcut: command.label == w.save
                ? stintShortcut(context, LogicalKeyboardKey.keyS)
                : null,
            icon: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  // Everywhere but on a phone the header has it.
  @override
  Widget? get searchAct => phone
      ? _Tool(CarbonIcons.search, label: w.searchOrAsk, onPressed: openSearch)
      : null;

  /// The button that begins what a place is made of: in words where there is
  /// room.
  Widget _begins(String label, VoidCallback act) => Builder(
    builder: (context) => context.isPhone
        ? _Tool(CarbonIcons.add, label: label, onPressed: act)
        : kit.button(context, label, act, sign: kit.sign(StudioSign.add)),
  );

  Widget _place() => switch (c.place) {
    Place.today => today(),
    Place.tasks => TasksPlace(host: this),
    // It is built like Today, and a page of its own.
    Place.time => KeyedSubtree(key: const ValueKey(Place.time), child: time()),
    Place.settings => SettingsPage(told: told),
    Place.projects => roomsPlace(this, overview: overview),
    _ => chatsPlace(this),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) return _signedOut();
      const places = Place.tabs;
      // Under one key, it keeps what is open as the window changes.
      final body = KeyedSubtree(
        key: _page,
        child: Semantics(
          container: true,
          child: StintPane.body(centred: true, child: _place()),
        ),
      );
      final shell = CarbonScaffold(
        // The side navigation is the look's own: it holds more than places.
        modeForWidth: (_) =>
            phone ? RawNavigationMode.bar : RawNavigationMode.rail,
        showNavigation: !phone || !opened,
        destinations: [
          for (final place in places)
            CarbonDestination(
              icon: switch (waitingIn(place)) {
                0 => Icon(_icons[signOfPlace(place)]),
                final count => _Counted(
                  w.number(count),
                  child: CarbonIcon(_icons[signOfPlace(place)]!),
                ),
              },
              label: w.nameOf(place),
              semanticLabel: [
                w.nameOf(place),
                if (waitingIn(place) > 0) waitingWords(place),
              ].join(w.listSeparator),
            ),
        ],
        selectedIndex: places.indexOf(phone ? c.place.inBar : c.place),
        onDestinationSelected: (i) => go(places[i]),
        body: body,
      );
      return CarbonTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            CarbonTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              body: w.tourSteps[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: phone
            ? shell
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(folded: folded),
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // A notice stands in the middle of the page beside it.
                          if (beside)
                            const RawToasterKeepClear(
                              edge: RawKeepClearEdge.start,
                              child: _Side(),
                            ),
                          Expanded(
                            child: beside
                                ? ColoredBox(
                                    color: context.colors.background,
                                    child: body,
                                  )
                                : shell,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      );
    },
  );

  Widget _signedOut() => CarbonScreen(
    body: CarbonStatusView(
      status: CarbonStatus.success,
      title: Text(w.signedOut),
      message: Text(w.teamName),
      actions: [
        CarbonButton.primary(
          onPressed: () => c.signIn(true),
          child: Text(w.returnToStudio),
        ),
      ],
    ),
  );
}
