part of '../stint_one_design.dart';

extension _Look on BuildContext {
  /// The app round the page, as One UI has it.
  _WorkspaceState get workspace => host as _WorkspaceState;
  OneThemeData get look => OneTheme.of(this);
  OneColors get colors => look.colors;

  /// How far the theme's corners are from the standard ones.
  double get corners => look.feel.corners ?? OneFeel.standard.corners!;
}

/// You look at the upper half and touch the lower: a page says its one answer
/// large in the empty part over it, and all there is to press lies under it, in
/// the thumb's reach. In a wide window the two halves lie beside each other.
class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _OneKit();

  final _page = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  double get _width => MediaQuery.sizeOf(context).width;

  /// Whether the window is a phone's: one page, its main action beside the bar.
  bool get phone => _width < 600;

  /// Whether the places stand at the window's side.
  bool get wide => _width >= oneWideWidth;

  /// Whether the projects and the chats stand there too.
  @override
  bool get beside => _width >= 1100;

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showOneCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          OneCommand(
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
  Widget? get searchAct => beside ? null : _search;

  Widget get _search => _Tool(
    OneIcons.search,
    label: w.searchOrAsk,
    // A phone has no keys to press.
    hint: wide
        ? '${w.searchOrAsk}  ${stintShortcut(context, LogicalKeyboardKey.keyK)}'
        : null,
    onPressed: openSearch,
  );

  /// What a phone's button beside the bar begins: what the open place is made
  /// of, and on Today any of them.
  Widget get _begin {
    final (label, act) = switch (c.place) {
      Place.tasks => (w.newTask, create),
      Place.projects => (w.newProject, newProject),
      Place.time => (w.addEntry, addTime),
      Place.chats => (w.newChat, newChat),
      _ => (w.startNew, null),
    };
    return Builder(
      builder: (anchor) => OneFloatingActionButton(
        icon: const OneIcon(OneIcons.add),
        semanticLabel: label,
        onPressed: act ?? () => startNew(anchor),
      ),
    );
  }

  /// The button that begins what a place is made of: in words where there is
  /// room.
  Widget _begins(String label, VoidCallback act) => Builder(
    builder: (context) => context.isPhone
        ? _Tool(OneIcons.add, label: label, onPressed: act)
        : kit.button(context, label, act, sign: kit.sign(StudioSign.add)),
  );

  /// A place whose pages open beside its list on a tablet: each half is a
  /// phone's page.
  Widget _halves(Widget list, Widget page) => LayoutBuilder(
    builder: (context, box) {
      final first = (box.maxWidth * .42).floorToDouble();
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: first,
            child: _Pane(width: first, child: list),
          ),
          SizedBox(
            width: box.maxWidth - first,
            child: _Pane(width: box.maxWidth - first, child: page),
          ),
        ],
      );
    },
  );

  Widget _place() {
    final halves =
        wide && !beside && !largeText(context) && c.state == DataState.ready;
    switch (c.place) {
      case Place.today:
        return today();
      case Place.tasks:
        return TasksPlace(host: this);
      // It is built like Today, and a page of its own.
      case Place.time:
        return KeyedSubtree(key: const ValueKey(Place.time), child: time());
      case Place.settings:
        return SettingsPage(told: told);
      case Place.projects:
        if (!halves) return roomsPlace(this, overview: overview);
        final open = c.openedProject ?? c.projects.first.id;
        return _halves(
          overview(open: open),
          OpenedPage(child: RoomPage(open, key: ValueKey(open))),
        );
      default:
        if (!halves) return chatsPlace(this);
        final open = c.openedChat ?? crew.chats.firstOrNull?.id;
        return _halves(
          _OpenRow(open, child: const ChatList()),
          OpenedPage(
            child: switch (crew.chatOf(open ?? 'new')) {
              final talk? => ChatPage(talk, key: ValueKey(talk.id)),
              null => const NewChat(),
            },
          ),
        );
    }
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
      return OneTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            OneTourStep(
              target: spot,
              side: side,
              title: Text(w.tourSteps[i].$1),
              body: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: OneScaffold(
          // A tablet's Settings has no way back of its own.
          showNavigation:
              wide || !opened || (!phone && c.place == Place.settings),
          glow: c.place == Place.today ? const OneGlow() : null,
          destinations: [
            for (final place in places)
              OneDestination(
                icon: kit.sign(signOfPlace(place)),
                selectedIcon: OneIcon(_openIcons[place]!),
                label: w.nameOf(place),
                badge: waitingIn(place) > 0 ? w.number(waitingIn(place)) : null,
                badgeLabel: waitingWords(place),
              ),
          ],
          selectedIndex: beside && within ? -1 : places.indexOf(c.place),
          onDestinationSelected: (i) => go(places[i]),
          floatingAction: phone ? _begin : null,
          sideActions: [
            KeyedSubtree(key: beside ? commandSpot : null, child: _search),
            Builder(
              builder: (anchor) => _Tool(
                OneIcons.add,
                label: w.startNew,
                onPressed: () => startNew(anchor),
              ),
            ),
            _Tool(
              OneIcons.settingsOutline,
              label: w.settings,
              onPressed: () => go(Place.settings),
            ),
          ],
          sideChildren: beside ? _side() : const [],
          body: body,
        ),
      );
    },
  );

  Widget _signedOut() => SafeArea(
    child: Center(
      child: OneStatusView(
        icon: const OneIcon(OneIcons.user),
        title: Text(w.signedOut),
        message: Text(w.teamName),
        actions: [
          OneButton.primary(
            onPressed: () => c.signIn(true),
            child: Text(w.returnToStudio),
          ),
        ],
      ),
    ),
  );
}

/// The places' icons where they are open.
const _openIcons = {
  Place.today: OneIcons.home,
  Place.tasks: OneIcons.checklist,
  Place.projects: OneIcons.folder,
  Place.time: OneIcons.clockFilled,
  Place.chats: OneIcons.chat,
};

/// Half of a tablet: what stands in it is laid out as on a phone of its
/// [width].
class _Pane extends StatelessWidget {
  const _Pane({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(size: Size(width, media.size.height)),
      child: ClipRect(child: child),
    );
  }
}
