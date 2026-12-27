part of '../stint_nothing.dart';

const _places = [
  NothingIcons.home,
  NothingIcons.checklist,
  NothingIcons.folder,
  NothingIcons.chart,
  NothingIcons.chat,
  NothingIcons.settings,
];

// The widest a page's content grows, and a column to read or fill in.
const double _measure = nothingPageWidth;
const double _reading = 760;

// The room between two groups.
const double _gap = 13;

// The list beside its detail.
const double _listWidth = 424;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => NothingToaster(child: pane));

  StintController get c => widget.model;
  StintWords get w => c.words;
  NothingThemeData get theme => NothingTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  // Projects and Team are two pages with one control over them: under this key
  // it goes from one to the other, so that its line moves with it.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, NothingTreeController<String>.new);
  late final budget = BudgetText(c);
  bool deciding = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();

  // On a phone a new task slides in over the page it was called from: that page
  // stays under it although the place is Tasks by then.
  Place _shown = Place.today;
  Place? _under;

  double get em => MediaQuery.textScalerOf(context).scale(14) / 14;
  bool get large => em >= 1.2;
  bool get phone => MediaQuery.sizeOf(context).width < 600;

  /// Whether the places stand in a bar at the page's foot.
  bool get bar =>
      NothingScaffold.modeFor(MediaQuery.sizeOf(context).width) ==
      RawNavigationMode.bar;

  // Settings has no place in that bar: it opens over the page it was called
  // from, and goes back to it.
  Place _behind = Place.today;
  bool get _settingsOver => bar && c.place == Place.settings;

  @override
  void dispose() {
    search.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (deciding) return false;
    deciding = true;
    try {
      final choice = await showNothingDialog<bool>(
        context: context,
        builder: (ctx) => NothingDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            NothingButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            NothingButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            NothingButton.primary(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(w.save),
            ),
          ],
        ),
      );
      return mounted && choice != null && (!choice || c.saveTask());
    } finally {
      deciding = false;
    }
  }

  Future<void> go(Place place) async {
    if (!await mayLeave() || !mounted) return;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(place);
  }

  Future<void> open(Task task) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      c.openTask(task);
    }
  }

  // How wide a column to read or fill in is in [whole]: where little would be
  // left beside it, it takes that too.
  double column(double whole) {
    final room = whole - 2 * margin;
    return room < _reading + 80 ? room : _reading;
  }

  Future<void> create() async {
    if (!await mayLeave() || !mounted) return;
    if (c.place != Place.tasks) c.navigate(Place.tasks);
    c.newTask();
  }

  void save() {
    if (c.signedIn &&
        !deciding &&
        c.place == Place.tasks &&
        c.draft?.dirty == true &&
        c.saveTask()) {
      releaseSaveFocus();
      showNothingToast(notices.forDetail(context), Text(w.saved));
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding) return;
    showNothingCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          NothingCommand(
            label: w.place(p),
            icon: NothingIcon(_places[p.index]),
            onPressed: () => go(p),
          ),
        NothingCommand(
          label: w.newTask,
          icon: const NothingIcon(NothingIcons.add),
          onPressed: create,
        ),
        NothingCommand(
          label: w.addEntry,
          icon: const NothingIcon(NothingIcons.timer),
          onPressed: addTime,
        ),
        NothingCommand(
          label: w.takeTour,
          icon: const NothingIcon(NothingIcons.info),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          NothingCommand(
            label: w.save,
            icon: const NothingIcon(NothingIcons.check),
            shortcut: stintShortcut(context, LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// Opens the command list. A phone has no keyboard to press K on, so its
  /// name there is without the keys.
  Widget get command => NothingTooltip(
    message: phone
        ? w.commands
        : '${w.commands}  ${stintShortcut(context, LogicalKeyboardKey.keyK)}',
    child: NothingIconButton(
      icon: const NothingIcon(NothingIcons.search),
      semanticLabel: w.commands,
      onPressed: palette,
    ),
  );

  /// A short form of its own: a sheet from below on a phone, a dialog on a
  /// wider window. [actions] stand at its end, the main one last.
  Future<T?> raise<T>({
    required String title,
    required WidgetBuilder builder,
    List<Widget> Function(void Function([T? result]) close)? actions,
  }) {
    if (phone) {
      final root = Navigator.of(context, rootNavigator: true);
      return showNothingBottomSheet<T>(
        context: context,
        title: Text(title),
        builder: builder,
        actions: actions?.call(([result]) => root.pop(result)) ?? const [],
      );
    }
    return showNothingDialog<T>(
      context: context,
      builder: (ctx) {
        final own =
            actions?.call(([result]) => Navigator.pop(ctx, result)) ??
            const <Widget>[];
        return NothingDialog(
          title: Text(title),
          content: builder(ctx),
          actions: [
            if (own.length > 1) ...own.take(own.length - 1),
            NothingButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            if (own.isNotEmpty) own.last,
          ],
        );
      },
    );
  }

  // A page's bar comes before what the page holds.
  final FocusTraversalPolicy _order = NothingTraversalPolicy();

  double get margin => phone ? 12 : 32;

  /// A page: its title and what is done on it, over [body] and, where there
  /// are many, [rows]: a sliver that builds those in view.
  Widget screen(
    String title,
    Widget Function(double width) body, {
    String? count,
    Widget? leading,
    List<Widget> actions = const [],
    double measure = _measure,
    Widget? rows,
  }) => LayoutBuilder(
    builder: (context, box) {
      final width = measure == _reading
          ? column(box.maxWidth)
          : math.min(box.maxWidth - 2 * margin, measure);
      return FocusTraversalGroup(
        policy: _order,
        child: CustomScrollView(
          // Each page keeps its own place.
          key: PageStorageKey(_under ?? c.place),
          slivers: [
            NothingSliverAppBar(
              title: count == null ? title : '$title  $count',
              leading: leading,
              actions: actions,
              automaticallyImplyLeading: false,
              maxWidth: width,
            ),
            NothingSliverPage(
              maxWidth: width,
              sliver: SliverMainAxisGroup(
                slivers: [
                  SliverToBoxAdapter(child: body(width)),
                  ?rows,
                ],
              ),
            ),
          ],
        ),
      );
    },
  );

  /// A list with what is open beside it: together no wider than a page, and in
  /// the middle like one.
  Widget _panes(Widget panes, {required bool sideBySide}) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: sideBySide ? _measure + 2 * margin : double.infinity,
      ),
      child: panes,
    ),
  );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: NothingSpinner(size: 28)),
      ),
    ),
    DataState.error => NothingStatusView(
      picture: _Pictures.warning,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        NothingButton(
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
  };

  /// The timer that runs, small, for the side of every other page.
  Widget? _running() {
    final timer = c.data.timer, task = c.currentTask('maya');
    if (timer == null || task == null) return null;
    final type = theme.textTheme;
    return NothingCard(
      onTap: () => go(Place.today),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(w.runningTimer, style: type.caps),
          const SizedBox(height: 10),
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, time) {
              final value = w.elapsed(time.data!.difference(timer.start));
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  textDirection: TextDirection.ltr,
                  semanticsLabel: w.elapsedLabel(value),
                  style: NothingTextTheme.sized(type.figure, 28),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(w.text(task.title), style: type.secondary),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return SafeArea(
          child: Center(
            child: NothingStatusView(
              picture: _Pictures.person,
              title: Text(w.signedOut),
              actions: [
                NothingButton.primary(
                  onPressed: () => c.signIn(true),
                  child: Text(w.returnToStudio),
                ),
              ],
            ),
          ),
        );
      }
      if (c.place != _shown) {
        _under = c.draft != null && _shown == Place.today ? _shown : null;
        if (c.place == Place.settings) _behind = _shown;
        _shown = c.place;
      } else if (c.draft == null) {
        _under = null;
      }
      final me = c.personName('maya');
      final places = bar ? Place.bar : Place.values;
      return NothingTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            NothingTourStep(
              target: spot,
              side: side,
              title: Text(w.tour[i].$1),
              body: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: NothingScaffold(
          destinations: [
            for (final p in places)
              NothingDestination(
                icon: NothingIcon(_places[p.index]),
                label: bar ? w.placeShort(p) : w.place(p),
              ),
          ],
          selectedIndex: places.indexOf(bar ? c.place.inBar : c.place),
          onDestinationSelected: (i) => go(places[i]),
          showNavigation:
              c.draft == null && c.openedProject == null && !_settingsOver,
          action: NothingFloatingActionButton(
            icon: const NothingIcon(NothingIcons.add),
            semanticLabel: c.place == Place.time ? w.addEntry : w.newTask,
            onPressed: c.place == Place.time ? addTime : create,
          ),
          header: Padding(
            padding: const EdgeInsetsDirectional.only(start: 9),
            child: Text(
              'Stint',
              style: NothingTextTheme.sized(theme.textTheme.headline, 26),
            ),
          ),
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: _gap,
            children: [
              if (c.place != Place.today) ?_running(),
              NothingListGroup(
                children: [
                  NothingListTile(
                    leading: NothingAvatar(
                      initials: _initials(me),
                      active: c.data.timer != null,
                    ),
                    title: Text(me),
                    subtitle: Text(w.teamName),
                    onTap: () => go(Place.settings),
                  ),
                ],
              ),
            ],
          ),
          // Every page here stands in the middle of its room.
          body: StintPane.body(
            centred: true,
            child: switch (c.place) {
              Place.today => today(),
              Place.assistant => assistant(),
              Place.tasks => tasks(),
              Place.settings => settings(),
              Place.projects => projectsPlace(),
              Place.time => time(),
            },
          ),
        ),
      );
    },
  );
}

String _initials(String name) => name
    .split(' ')
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part.characters.first.toUpperCase())
    .join();

// A section of a page: its name and a word at the name's end, then rows, each
// on a card of its own, or one card with [child].
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    this.aside,
    this.over = false,
    this.rows,
    this.child,
  });
  final String title;
  final String? aside;

  /// Whether [aside] tells of more than was planned.
  final bool over;
  final List<Widget>? rows;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      NothingSectionHeader(
        title: Text(title),
        trailing: switch (aside) {
          final words? => Text(
            words,
            style: over
                ? TextStyle(color: NothingTheme.of(context).colors.danger)
                : null,
          ),
          null => null,
        },
      ),
      if (rows case final list?) NothingListGroup(children: list),
      if (child case final piece?) NothingCard(child: piece),
    ],
  );
}

// What stands in an empty pane: in its middle, and scrolling where the pane is
// shorter than it.
Widget _centred(Widget child) => LayoutBuilder(
  builder: (_, box) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: box.maxHeight),
      child: Center(child: child),
    ),
  ),
);

// A button beside a field that grows: on the middle of the field's last line.
class _ByField extends StatelessWidget {
  const _ByField(this.child);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final type = NothingTheme.of(context).textTheme, words = type.body;
    final line = MediaQuery.textScalerOf(context).scale(words.fontSize!);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: math.max(
          type.density == NothingDensity.compact ? 44 : 56,
          line * (words.height ?? 1.4) + 16,
        ),
      ),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}

// The head of a page opened from a list: the way back, its name and what
// stands at its end.
class _PageHead extends StatelessWidget {
  const _PageHead({
    required this.title,
    required this.pushed,
    required this.onClose,
    this.end,
  });
  final String? title;

  /// Whether it covers its list, with an arrow back, rather than stand beside
  /// it, with a cross.
  final bool pushed;
  final VoidCallback onClose;
  final Widget? end;

  @override
  Widget build(BuildContext context) => MediaQuery.removePadding(
    context: context,
    // The page round it keeps the status bar's room.
    removeTop: true,
    child: NothingAppBar(
      automaticallyImplyLeading: false,
      leading: NothingIconButton.plain(
        icon: NothingIcon(pushed ? NothingIcons.back : NothingIcons.close),
        semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
        onPressed: onClose,
      ),
      title: title == null ? null : Text(title!),
      actions: [?end],
      style: const NothingStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.zero),
      ),
    ),
  );
}
