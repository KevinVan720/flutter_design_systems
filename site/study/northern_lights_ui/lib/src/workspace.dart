part of '../stint_northern_lights.dart';

const _places = [
  AuroraIcons.home,
  AuroraIcons.check,
  AuroraIcons.folder,
  AuroraIcons.clock,
  AuroraIcons.chat,
  AuroraIcons.settings,
];

// The widest a page's content grows, and a column to read or fill in.
const double _measure = 1160;
const double _reading = 640;

// The room between two panels.
const double _gap = 12;

// The list beside its detail.
const double _listWidth = 424;

// A panel of rows: their words stand 20 in, as a section's title does.
const _rowsRoom = AuroraStyle(
  padding: WidgetStatePropertyAll(EdgeInsets.all(10)),
);

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => AuroraToaster(child: pane));

  StintController get c => widget.model;
  StintWords get w => c.words;
  AuroraThemeData get theme => AuroraTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  // Projects and Team are two pages with one control over them: under this key
  // it goes from one to the other, so that its light moves with it.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, AuroraTreeController<String>.new);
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
      final choice = await showAuroraDialog<bool>(
        context: context,
        builder: (ctx) => AuroraDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            AuroraButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            AuroraButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            AuroraButton.primary(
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
      showAuroraToast(notices.forDetail(context), Text(w.saved));
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding) return;
    showAuroraCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          AuroraCommand(
            label: w.place(p),
            icon: AuroraIcon(_places[p.index]),
            onPressed: () => go(p),
          ),
        AuroraCommand(
          label: w.newTask,
          icon: const AuroraIcon(AuroraIcons.add),
          onPressed: create,
        ),
        AuroraCommand(
          label: w.addEntry,
          icon: const AuroraIcon(AuroraIcons.timer),
          onPressed: addTime,
        ),
        AuroraCommand(
          label: w.takeTour,
          icon: const AuroraIcon(AuroraIcons.info),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          AuroraCommand(
            label: w.save,
            icon: const AuroraIcon(AuroraIcons.check),
            shortcut: stintShortcut(context, LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// Opens the command list. A phone has no keyboard to press K on, so its
  /// name there is without the keys.
  Widget get command => AuroraTooltip(
    message: phone
        ? w.commands
        : '${w.commands}  ${stintShortcut(context, LogicalKeyboardKey.keyK)}',
    child: AuroraIconButton.plain(
      icon: const AuroraIcon(AuroraIcons.search),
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
      return showAuroraBottomSheet<T>(
        context: context,
        title: Text(title),
        builder: builder,
        actions: actions?.call(([result]) => root.pop(result)) ?? const [],
      );
    }
    return showAuroraDialog<T>(
      context: context,
      builder: (ctx) {
        final own =
            actions?.call(([result]) => Navigator.pop(ctx, result)) ??
            const <Widget>[];
        return AuroraDialog(
          title: Text(title),
          content: builder(ctx),
          actions: [
            if (own.length > 1) ...own.take(own.length - 1),
            AuroraButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            if (own.isNotEmpty) own.last,
          ],
        );
      },
    );
  }

  double get margin => phone ? 14 : 24;

  /// A page: its title and what is done on it, over [body] and, where there
  /// are many, [rows]: a sliver that builds those in view. [head] stands in
  /// the title's place on a page opened over another.
  Widget screen(
    String title,
    Widget Function(double width) body, {
    String? over,
    String? count,
    List<Widget> actions = const [],
    double measure = _measure,
    Widget? head,
    Widget? rows,
  }) => LayoutBuilder(
    builder: (context, box) {
      final width = measure == _reading
          ? column(box.maxWidth)
          : math.min(box.maxWidth - 2 * margin, measure);
      final pad = MediaQuery.paddingOf(context);
      final side = (box.maxWidth - width) / 2;
      final foot = pad.bottom + 32;
      return CustomScrollView(
        // Each page keeps its own place.
        key: PageStorageKey(_under ?? c.place),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              side,
              pad.top + (head != null ? 8 : (phone ? 20 : 26)),
              side,
              rows == null ? foot : 0,
            ),
            sliver: SliverList.list(
              children: [
                head ??
                    _Head(
                      title: title,
                      over: over,
                      count: count,
                      actions: actions,
                    ),
                SizedBox(height: head != null ? 12 : (phone ? 16 : 20)),
                body(width),
              ],
            ),
          ),
          if (rows != null)
            SliverPadding(
              padding: EdgeInsets.fromLTRB(side, 0, side, foot),
              sliver: rows,
            ),
        ],
      );
    },
  );

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: AuroraSpinner(size: 28)),
      ),
    ),
    DataState.error => AuroraStatusView(
      icon: AuroraIcons.warning,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        AuroraButton(
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return SafeArea(
          child: Center(
            child: AuroraStatusView(
              icon: AuroraIcons.user,
              title: Text(w.signedOut),
              actions: [
                AuroraButton.primary(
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
        _shown = c.place;
      } else if (c.draft == null) {
        _under = null;
      }
      final me = c.personName('maya');
      final bar =
          AuroraScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
          RawNavigationMode.bar;
      final places = bar ? Place.bar : Place.values;
      return AuroraTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            AuroraTourStep(
              target: spot,
              side: side,
              title: Text(w.tour[i].$1),
              body: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: AuroraScaffold(
          destinations: [
            for (final p in places)
              AuroraDestination(
                icon: AuroraIcon(_places[p.index]),
                label: bar ? w.placeShort(p) : w.place(p),
              ),
          ],
          selectedIndex: places.indexOf(bar ? c.place.inBar : c.place),
          onDestinationSelected: (i) => go(places[i]),
          showNavigation: c.draft == null && c.openedProject == null,
          header: Padding(
            padding: const EdgeInsetsDirectional.only(start: 11),
            // On one line with the page's title, whose row has buttons in it.
            child: SizedBox(
              height: _touch(context) ? 44 : 38,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text('Stint', style: theme.textTheme.title),
              ),
            ),
          ),
          footer: AuroraListTile(
            leading: AuroraAvatar(initials: _initials(me), size: 30),
            title: Text(me),
            subtitle: Text(w.teamName),
            onTap: () => go(Place.settings),
          ),
          // Every page here stands in the middle of its room.
          body: StintPane.body(
            centred: true,
            child: switch (c.place) {
              Place.today => today(),
              Place.tasks => tasks(),
              Place.settings => settings(),
              Place.projects => projectsPlace(),
              Place.time => time(),
              Place.assistant => assistant(),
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

// A page's title, a quiet line over it and what is done on the page.
class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    this.over,
    this.count,
    this.actions = const [],
  });
  final String title;
  final String? over, count;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final type = AuroraTheme.of(context).textTheme;
    final c = AuroraTheme.of(context).colors;
    final line = over;
    final heading = Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          text: title,
          children: [
            if (count case final number?)
              TextSpan(
                text: '  $number',
                style: TextStyle(color: c.inkFaint),
              ),
          ],
        ),
        style: type.headline,
      ),
    );
    final quiet = line == null
        ? null
        : Text(line, style: type.body.copyWith(color: c.inkMuted));
    // On a phone a title under a line has its own width whole.
    if (quiet != null && MediaQuery.sizeOf(context).width < 600) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(child: quiet),
              ...actions,
            ],
          ),
          const SizedBox(height: 4),
          heading,
        ],
      );
    }
    // Where large text has no room for both, the actions go under the title.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: over == null
            ? WrapCrossAlignment.center
            : WrapCrossAlignment.end,
        spacing: 8,
        runSpacing: 12,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (quiet != null) ...[quiet, const SizedBox(height: 2)],
              heading,
            ],
          ),
          if (actions.isNotEmpty)
            Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}

// A section of a page: its title and a word at the title's end, then rows
// whose words stand on the title's edge.
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    this.aside,
    this.over = false,
    this.rows = false,
    required this.child,
  });
  final String title;
  final String? aside;

  /// Whether [aside] tells of more than was planned.
  final bool over;
  final bool rows;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    return AuroraCard(
      style: rows
          ? const AuroraStyle(
              padding: WidgetStatePropertyAll(
                EdgeInsets.fromLTRB(10, 18, 10, 10),
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: rows ? 10 : 0),
            // Large text takes a line each.
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              children: [
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.heading),
                ),
                if (aside case final words?)
                  Text(
                    words,
                    style: theme.textTheme.secondary.copyWith(
                      color: over ? theme.colors.warning : null,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: rows ? 6 : 14),
          child,
        ],
      ),
    );
  }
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

// The head of a page opened from a list: the way back, its name and what
// stands at its end.
class _PageHead extends StatelessWidget {
  const _PageHead({
    required this.title,
    required this.pushed,
    required this.onClose,
    this.end,
  });
  final String title;

  /// Whether it covers its list, with an arrow back, rather than stand beside
  /// it, with a cross.
  final bool pushed;
  final VoidCallback onClose;
  final Widget? end;

  @override
  Widget build(BuildContext context) => _Outset(
    // The arrow stands on the page's edge, its round face past it.
    start: pushed ? 12 : 10,
    child: Row(
      children: [
        AuroraIconButton.plain(
          icon: AuroraIcon(pushed ? AuroraIcons.back : AuroraIcons.close),
          semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
          onPressed: onClose,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: AuroraTheme.of(context).textTheme.title),
          ),
        ),
        ?end,
      ],
    ),
  );
}
