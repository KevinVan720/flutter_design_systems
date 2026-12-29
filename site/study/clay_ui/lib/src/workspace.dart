part of '../stint_clay.dart';

extension _Look on BuildContext {
  /// The app round the page, as Clay has it.
  _WorkspaceState get table => host as _WorkspaceState;

  /// The corners of what Stint draws itself.
  RawCornerScale get corners => clayTheme.shapeScheme.corners;
}

class _WorkspaceState extends State<_Workspace> with StudioHost<_Workspace> {
  @override
  StintController get c => widget.model;
  @override
  StudioKit get kit => const _ClayKit();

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
    showClayCommandPalette(
      context,
      hintText: w.searchOrAsk,
      commands: [
        for (final command in commands)
          ClayCommand(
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
  bool get beside =>
      MediaQuery.sizeOf(context).width >= ClayMetrics.sidebarBreakpoint;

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

  /// The one ball in the accent: what can be begun.
  Widget get _startNew => Builder(
    builder: (anchor) => ClayIconButton.filled(
      tooltip: w.startNew,
      icon: const Icon(LucideIcons.plus),
      onPressed: () => startNew(anchor),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: crew,
    builder: (context, _) {
      if (!c.signedIn) {
        return ClayScreen(
          body: ClayStateView(
            state: ClayState.success,
            icon: const Icon(LucideIcons.doorOpen),
            title: Text(w.signedOut),
            actions: [
              ClayButton.filled(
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
      return ClayTour(
        steps: [
          for (final (i, (spot, side)) in [
            (needsSpot, beside ? RawPopoverSide.end : RawPopoverSide.below),
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            ClayTourStep(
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
                color: context.clayTheme.colors.background,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // What is said at the foot stands in the middle of the page.
                    const StintSide(child: _SideList()),
                    Expanded(child: Semantics(container: true, child: body)),
                  ],
                ),
              )
            : ClayTheme(
                // An outline goes round the open place alone.
                data: context.clayTheme.copyWith(
                  navigationBarStyle: ClayStyle(
                    side: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.selected)
                          ? null
                          : BorderSide.none,
                    ),
                  ),
                ),
                child: ClayScaffold(
                  destinations: [
                    for (final place in places)
                      ClayDestination(
                        icon: _Waits(
                          waitingIn(place),
                          child: kit.sign(signOfPlace(place)),
                        ),
                        // What the bead stands for is said.
                        label: _saying(
                          w.nameOf(place),
                          waitingIn(place) > 0 ? waitingWords(place) : null,
                        ),
                      ),
                  ],
                  selectedIndex: places.indexOf(
                    phone ? c.place.inBar : c.place,
                  ),
                  onDestinationSelected: (i) => go(places[i]),
                  showNavigation: !opened,
                  action: _startNew,
                  body: body,
                ),
              ),
      );
    },
  );
}

/// A place's sign, with a bead of the accent on it while something waits there.
class _Waits extends StatelessWidget {
  const _Waits(this.count, {required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      if (count > 0)
        PositionedDirectional(
          top: -3,
          end: -5,
          child: SizedBox.square(
            dimension: 11,
            child: ClaySurface(
              decoration: ClaySurfaceDecoration.raised(
                context.clayTheme.colors,
                color: context.clayTheme.colors.accent,
                radius: 6,
              ),
            ),
          ),
        ),
    ],
  );
}

/// [name], heard with what [more] there is to say of it.
Text _saying(String name, String? more, {String? shown}) => more == null
    ? Text(name, maxLines: 1)
    : Text.rich(
        TextSpan(text: shown ?? name, semanticsLabel: '$name, $more'),
        maxLines: 1,
      );
