part of '../stint_streamline.dart';

/// How wide a page's content is at most, and from which window's width on the
/// places stand at its side in words.
const double _pageWidth = 1200, _wideWidth = 1024;

extension _Look on BuildContext {
  /// The app round the page, as Streamline has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  StreamlineThemeData get look => StreamlineTheme.of(this);
  StreamlineColors get colors => look.colors;
  bool get isDark => colors.brightness == Brightness.dark;

  Color get accent => colors.accent;

  /// A signal at clear.
  Color get good => isDark ? const Color(0xFF7CC79A) : const Color(0xFF256B45);

  /// [words] as the look's labels are lettered.
  String capitals(String words) => look.textTheme.capitals
      ? look.textTheme.caps(words, Localizations.maybeLocaleOf(this))
      : words;
}

/// The day is an express train: the timer is its speedometer, the plan its line
/// of stops with the train at the one that runs, and a question is a signal set
/// to stop.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _StreamlineKit();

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
  @override
  bool get beside => wide;

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showStreamlineCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          StreamlineCommand(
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

  @override
  Widget? get searchAct => wide ? null : _search;

  Widget get _search => _Tool(
    StreamlineIcons.search,
    label: w.searchOrAsk,
    onPressed: openSearch,
  );

  /// The button that begins what a place is made of: in words where there is
  /// room.
  Widget _begins(String label, VoidCallback act) => Builder(
    builder: (context) => context.isPhone
        ? _Tool(StreamlineIcons.plus, label: label, onPressed: act)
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
      // Among the projects and chats at the side the open one is marked itself.
      final within = switch (c.place) {
        Place.projects => c.openedProject != null,
        Place.chats => c.openedChat != null,
        _ => false,
      };
      return StreamlineTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, RawPopoverSide.below),
            (timerSpot, RawPopoverSide.above),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            StreamlineTourStep(
              target: spot,
              side: side,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: StreamlineScaffold(
          // A tablet's Settings has no way back of its own.
          showNavigation:
              wide || !opened || (!phone && c.place == Place.settings),
          destinations: [
            for (final place in places)
              StreamlineDestination(
                icon: switch (waitingIn(place)) {
                  0 => StreamlineIcon(_placeIcons[place]!),
                  final count => _Counted(
                    _placeIcons[place]!,
                    count: count,
                    // At the side its name follows at once.
                    out: wide ? 5 : 7,
                  ),
                },
                label: w.nameOf(place),
                semanticLabel: [
                  w.nameOf(place),
                  if (waitingIn(place) > 0) waitingWords(place),
                ].join(w.listSeparator),
              ),
          ],
          selectedIndex: wide && within ? -1 : places.indexOf(c.place),
          onDestinationSelected: (i) => go(places[i]),
          header: const _StintMark(),
          action: LayoutBuilder(
            builder: (context, box) {
              final begin = Builder(
                builder: (anchor) => _Tool(
                  StreamlineIcons.plus,
                  label: w.startNew,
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
          footer: wide ? _Links(this) : null,
          body: body,
        ),
      );
    },
  );

  Widget _signedOut() => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: StreamlineStatusView(
          tone: StreamlineTone.success,
          icon: const StreamlineIcon(StreamlineIcons.success),
          title: Text(w.signedOut),
          message: Text(w.teamName),
          actions: [
            StreamlineButton.primary(
              onPressed: () => c.signIn(true),
              child: Text(w.returnToStudio),
            ),
          ],
        ),
      ),
    ),
  );
}

const _placeIcons = {
  Place.today: _Glyphs.train,
  Place.tasks: StreamlineIcons.list,
  Place.projects: StreamlineIcons.folder,
  Place.time: StreamlineIcons.clock,
  Place.chats: StreamlineIcons.comment,
};
