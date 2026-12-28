part of '../stint_brutal.dart';

extension _Look on BuildContext {
  /// The app round the page, as Brutalism has it.
  _WorkspaceState get desk => host as _WorkspaceState;

  /// The sheet the pages are printed on.
  _BrutalKit get sheet => desk.kit;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  _BrutalKit get kit => _BrutalKit(
    cut: context.brutalTheme.shape != null,
    margin: BrutalSpacing.pageMargin(MediaQuery.sizeOf(context).width),
  );

  final _page = GlobalKey();

  /// Projects and Team are two pages with one control over them: under this key
  /// it goes from one to the other, so its mark moves rather than starts anew.
  final projectTabs = GlobalKey();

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
    showBrutalCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          BrutalCommand(
            label: command.label,
            group: command.group,
            keywords: command.keywords,
            icon: command.leading,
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
      : _Sign(
          LucideIcons.search,
          label: w.searchOrAsk,
          hint: context.isPhone
              ? null
              : '${w.searchOrAsk}${w.dot}${stintShortcut(context, LogicalKeyboardKey.keyK)}',
          onPressed: openSearch,
        );

  /// What can be begun.
  Widget get _startNew => Builder(
    builder: (anchor) => _Sign(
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
        return BrutalScreen(
          body: BrutalStateView(
            state: BrutalState.success,
            icon: const Icon(LucideIcons.doorOpen),
            title: Text(w.signedOut),
            actions: [
              BrutalButton.filled(
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ],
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
      return BrutalTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            BrutalTourStep(
              target: spot,
              side: side,
              title: w.tourSteps[i].$1,
              body: w.tourSteps[i].$2,
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: beside
            ? ColoredBox(
                color: context.brutalTheme.colors.paper,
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
            : BrutalAppShell(
                brand: const Text('Stint'),
                // A phone's places stand in a row under its page, a tablet's
                // beside it.
                modeForWidth: (width) => width < 600
                    ? RawNavigationMode.bar
                    : RawNavigationMode.rail,
                destinations: [
                  for (final place in places)
                    BrutalDestination(
                      icon: _Waits(
                        waitingIn(place) > 0,
                        child: kit.sign(signOfPlace(place)),
                      ),
                      // What the mark stands for is said.
                      label: waitingIn(place) > 0
                          ? Text.rich(
                              TextSpan(
                                text: context.brutalTheme.letters(
                                  w.nameOf(place),
                                  locale: Localizations.localeOf(context),
                                ),
                                semanticsLabel:
                                    '${w.nameOf(place)}, ${waitingWords(place)}',
                              ),
                            )
                          : Text(w.nameOf(place)),
                    ),
                ],
                selectedIndex: places.indexOf(phone ? c.place.inBar : c.place),
                onDestinationSelected: (i) => go(places[i]),
                showPlaces: !opened,
                child: body,
              ),
      );
    },
  );
}

/// A place's sign, with a square of the colour at it while something [waits]
/// there.
class _Waits extends StatelessWidget {
  const _Waits(this.waits, {required this.child});

  final bool waits;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.brutalTheme.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        if (waits)
          PositionedDirectional(
            top: -4,
            end: -7,
            child: SizedBox.square(
              dimension: 11,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.lead,
                  border: Border.all(color: c.onBlock, width: 1.5),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
