part of '../stint_keycap.dart';

extension _Look on BuildContext {
  /// The app round the page, as Keycap has it.
  _WorkspaceState get desk => host as _WorkspaceState;

  /// How high the bar over a page is: a phone's is Keycap's own, which stands
  /// under its status bar. In a wider window its keys are clear of the edge, and
  /// on the line of the one over the places beside the page.
  double get barHeight {
    if (isPhone) return KeycapAppBar.height;
    final theme = keycapTheme;
    final key = KeycapMetrics.grown(
      this,
      keycapHeight(theme, KeycapStrength.half),
      theme.textTheme.label,
    );
    final clear = desk.beside ? KeycapSpacing.medium : KeycapSpacing.regular;
    return math.max(KeycapAppBar.height, key + 2 * clear);
  }
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _KeycapKit();

  final _page = GlobalKey();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();

  // What the tour points at on Today.
  final needsSpot = GlobalKey(),
      timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      commandSpot = GlobalKey();

  /// Whether 1, 2 and 3 press the answers on Today. Keys that act alone have to
  /// be able to be turned off: a person who speaks to their computer sends them
  /// by accident.
  bool numberKeys = true;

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
    if (beside)
      SettingLine(
        w.numberKeys,
        KeycapSwitch(
          semanticLabel: w.numberKeys,
          value: numberKeys,
          onChanged: (on) => setState(() => numberKeys = on),
        ),
      ),
  ];

  /// Search, over any page.
  void openSearch() {
    if (!maySearch) return;
    showKeycapCommandPalette(
      context: context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          RawCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            leading: command.leading,
            onPressed: command.run,
          ),
      ],
    );
  }

  /// The side list with its search stands beside the page.
  @override
  bool get beside => MediaQuery.sizeOf(context).width >= 1040;

  // A phone has no keyboard to press K on.
  @override
  Widget? get searchAct => beside
      ? null
      : _Key(
          LucideIcons.search,
          label: w.searchOrAsk,
          hint: context.isPhone
              ? null
              : '${w.searchOrAsk}${w.dot}${stintShortcut(context, LogicalKeyboardKey.keyK)}',
          onPressed: openSearch,
        );

  /// What can be begun.
  Widget get _startNew => Builder(
    builder: (anchor) => _Key(
      LucideIcons.plus,
      label: w.startNew,
      onPressed: () => startNew(anchor),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return KeycapScreen(
          body: KeycapEmptyState(
            icon: const Icon(LucideIcons.doorOpen),
            title: Text(w.signedOut),
            action: KeycapButton.accent(
              onPressed: () => c.signIn(true),
              child: Text(w.returnToStudio),
            ),
          ),
        );
      }
      // Under one key, it keeps what is open as the window changes.
      final body = KeyedSubtree(
        key: _page,
        child: StintPane.body(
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
      final phone = context.isPhone;
      final places = [...Place.tabs, if (!phone) Place.settings];
      return KeycapTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            KeycapTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              description: Text(w.tourSteps[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: beside
            ? ColoredBox(
                color: context.keycapTheme.colors.background,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // What is said at the foot stands in the middle of the page.
                    const RawToasterKeepClear(
                      edge: RawKeepClearEdge.start,
                      child: _SideList(),
                    ),
                    Expanded(child: Semantics(container: true, child: body)),
                  ],
                ),
              )
            : KeycapScaffold(
                // A phone's keys lie in a row under its page, a tablet's beside
                // it.
                modeForWidth: (width) => width < 600
                    ? RawNavigationMode.bar
                    : RawNavigationMode.rail,
                destinations: [
                  for (final place in places)
                    KeycapDestination(
                      icon: _Waits(
                        waitingIn(place) > 0,
                        child: kit.sign(signOfPlace(place)),
                      ),
                      label: Text(w.nameOf(place)),
                      // What the light stands for is said.
                      semanticLabel: waitingIn(place) > 0
                          ? '${w.nameOf(place)}, ${waitingWords(place)}'
                          : null,
                    ),
                ],
                selectedIndex: places.indexOf(phone ? c.place.inBar : c.place),
                onDestinationSelected: (i) => go(places[i]),
                showNavigation: !opened,
                action: _startNew,
                body: body,
              ),
      );
    },
  );
}

/// A place's sign, with a small light at it while something [waits] there.
class _Waits extends StatelessWidget {
  const _Waits(this.waits, {required this.child});

  final bool waits;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (waits)
        const PositionedDirectional(
          top: -3,
          end: -5,
          child: ExcludeSemantics(child: KeycapBadge.dot()),
        ),
    ],
  );
}

/// The words of Stint that only this look has.
extension on StintWords {
  String get numberKeys {
    final today = nameOf(Place.today);
    return switch (language) {
      StintLanguage.en => 'Answer on $today with the number keys',
      StintLanguage.ar => 'الإجابة في «$today» بمفاتيح الأرقام',
      StintLanguage.zh => '在“$today”页用数字键回答',
      StintLanguage.es => 'Responder en $today con las teclas numéricas',
    };
  }
}
