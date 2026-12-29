part of '../stint_cyberdeck.dart';

extension _Look on BuildContext {
  /// The app round the page, as Cyberpunk has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  CyberdeckThemeData get look => CyberdeckTheme.of(this);
  CyberdeckColors get colors => look.colors;
  bool get isDark => colors.brightness == Brightness.dark;

  /// What is lit: the fill's colour, on a pale page its darker edge.
  Color get lit => isDark ? colors.fill : colors.fillEdge;

  /// [words] as the look's labels are lettered.
  String capitals(String words) => look.textTheme.lettering.capitals
      ? upperCaseFor(words, Localizations.maybeLocaleOf(this))
      : words;
}

/// The studio is a net, and Stint is Maya's deck into it: Today draws who is
/// wired to which project at this moment, her timer is her own wire, and what
/// needs her breaks in as an alert.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _CyberKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  double get _width => MediaQuery.sizeOf(context).width;

  /// Whether the window is a phone's: one page, the places at its foot.
  bool get phone => _width < 600;

  /// Whether the places stand at the window's side in words, and the projects
  /// and the chats under them.
  bool get wide => _width >= _wideWidth;

  /// From where on Today is two columns, and holds its words in both.
  static const double _twoColumns = 1240;
  @override
  bool get beside => wide;

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showCyberdeckCommandPalette(
      context: context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            shortcut: command.label == w.save
                ? stintShortcut(context, LogicalKeyboardKey.keyS)
                : null,
            leading: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  @override
  Widget? get searchAct => wide ? null : _search;

  Widget get _search =>
      _Tool(LucideIcons.search, label: w.searchOrAsk, onPressed: openSearch);

  /// The button that begins what a place is made of: in words where there is
  /// room.
  Widget _begins(String label, VoidCallback act) => Builder(
    builder: (context) => context.isPhone
        ? _Tool(LucideIcons.plus, label: label, onPressed: act)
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

  /// A place's name: in a bar or a rail all are as large as the longest can be.
  Widget _named(Place place) {
    String shown(Place place) => context.capitals(w.nameOf(place));
    return StintFit(
      names: [for (final place in Place.tabs) shown(place)],
      letters: wide ? 12 : 6,
      child: StintTitle(shown(place)),
    );
  }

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
      // Among the projects and chats at the side the open one is marked itself.
      final within = switch (c.place) {
        Place.projects => c.openedProject != null,
        Place.chats => c.openedChat != null,
        _ => false,
      };
      return CyberdeckTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, RawPopoverSide.below),
            (timerSpot, RawPopoverSide.above),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            CyberdeckTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              body: w.tourSteps[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: CyberdeckScaffold(
          // A tablet's Settings has no way back of its own.
          showNavigation:
              wide || !opened || (!phone && c.place == Place.settings),
          destinations: [
            for (final place in places)
              CyberdeckDestination(
                icon: switch (waitingIn(place)) {
                  0 => Icon(_placeIcons[place]),
                  final count => _Counted(
                    w.number(count),
                    out: 9,
                    child: Icon(_placeIcons[place]),
                  ),
                },
                label: _named(place),
                semanticLabel: [
                  w.nameOf(place),
                  if (waitingIn(place) > 0) waitingWords(place),
                ].join(w.listSeparator),
              ),
          ],
          selectedIndex: wide && within && _Links._roomOf(context) != null
              ? -1
              : places.indexOf(c.place),
          onDestinationSelected: (i) => go(places[i]),
          header: const _StintMark(),
          action: LayoutBuilder(
            builder: (context, box) {
              final begin = Builder(
                builder: (anchor) => _Tool(
                  LucideIcons.plus,
                  label: w.startNew,
                  outlined: true,
                  onPressed: () => startNew(anchor),
                ),
              );
              if (box.maxWidth < 120) return begin;
              return Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: KeyedSubtree(
                      key: wide ? commandSpot : null,
                      child: _SearchKey(onPressed: openSearch),
                    ),
                  ),
                  begin,
                ],
              );
            },
          ),
          sideFooter: _Links(this),
          body: body,
        ),
      );
    },
  );

  Widget _signedOut() => CyberdeckScreen(
    showBus: false,
    body: CyberdeckStatusView(
      kind: CyberdeckStatusKind.success,
      title: Text(w.signedOut),
      message: Text(w.teamName),
      action: CyberdeckButton.primary(
        onPressed: () => c.signIn(true),
        child: Text(w.returnToStudio),
      ),
    ),
  );
}

const _placeIcons = {
  Place.today: LucideIcons.waypoints,
  Place.tasks: LucideIcons.listChecks,
  Place.projects: LucideIcons.folder,
  Place.time: LucideIcons.clock3,
  Place.chats: LucideIcons.messageSquare,
};
