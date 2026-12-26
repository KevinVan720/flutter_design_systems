part of '../stint_hyper.dart';

// The places, their icon in the bar and in the list at the side.
const _places = [
  (Place.today, HyperIcons.home, HyperIcons.homeOutline),
  (Place.tasks, HyperIcons.checklist, HyperIcons.checklistOutline),
  (Place.projects, HyperIcons.folder, HyperIcons.folderOutline),
  (Place.time, HyperIcons.clockFilled, HyperIcons.clock),
  (Place.assistant, HyperIcons.chat, HyperIcons.chatOutline),
  (Place.settings, HyperIcons.settings, HyperIcons.settingsOutline),
];

// The projects' own colours, as tiles.
const _projectTiles = {
  'studio': (Color(0xFF3482FF), HyperIcons.shop),
  'guide': (Color(0xFF7667F8), HyperIcons.compass),
  'workshops': (Color(0xFFFF6700), HyperIcons.brush),
  'signs': (Color(0xFF17B26A), HyperIcons.flag),
  'fair': (Color(0xFFFFB300), HyperIcons.book),
};

const _faceColors = {
  'maya': Color(0xFF3482FF),
  'sam': Color(0xFFFF6700),
  'noor': Color(0xFF7667F8),
  'inez': Color(0xFF17B26A),
  'leo': Color(0xFFFFB300),
};

// The room between two cards, and a column to read or fill in.
const double _gap = 12;
const double _reading = 640;

// The list beside its detail.
const double _listWidth = 420;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => HyperToaster(child: pane));

  StintController get c => widget.model;
  StintWords get w => c.words;
  HyperThemeData get theme => HyperTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  // Projects and Team are two pages with one control over them: under this key
  // it goes from one to the other, so that its pill moves with it.
  final projectTabs = GlobalKey();

  // What stands on the open page's ground.
  final page = GlobalKey();
  late final projectTree = ProjectTree(c, HyperTreeController<String>.new);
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
  bool get wide => MediaQuery.sizeOf(context).width >= hyperWideWidth;

  // A page's sides.
  double get margin => wide ? 24 : 12;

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
      final choice = await showHyperDialog<bool>(
        context: context,
        builder: (ctx) => HyperDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            HyperButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            HyperButton.primary(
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
      if (c.place != Place.tasks) c.navigate(Place.tasks);
    }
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
      showHyperToast(notices.forDetail(context), Text(w.saved));
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding) return;
    showHyperCommandPalette(
      // From the open page: over Today's picture it is glass.
      page.currentContext ?? context,
      hintText: w.findCommand,
      commands: [
        for (final (place, _, icon) in _places)
          HyperCommand(
            label: w.place(place),
            icon: HyperIcon(icon),
            onPressed: () => go(place),
          ),
        HyperCommand(
          label: w.newTask,
          icon: const HyperIcon(HyperIcons.add),
          onPressed: create,
        ),
        HyperCommand(
          label: w.addEntry,
          icon: const HyperIcon(HyperIcons.timer),
          onPressed: addTime,
        ),
        HyperCommand(
          label: w.takeTour,
          icon: const HyperIcon(HyperIcons.info),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          HyperCommand(
            label: w.save,
            icon: const HyperIcon(HyperIcons.check),
            shortcut: stintShortcut(context, LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// Opens the command list. A phone has no keyboard to press K on, so its
  /// name there is without the keys.
  Widget get command => HyperTooltip(
    message: wide
        ? '${w.commands}  ${stintShortcut(context, LogicalKeyboardKey.keyK)}'
        : w.commands,
    child: HyperIconButton.plain(
      icon: const HyperIcon(HyperIcons.search),
      semanticLabel: w.commands,
      onPressed: palette,
    ),
  );

  /// A short form of its own: a sheet from below on a phone, a dialog on a
  /// wider window, with [action] as its main button. [other] takes the place
  /// of Cancel.
  Future<bool?> raise({
    required String title,
    required WidgetBuilder builder,
    required String action,
    required bool Function() onAction,
    String? other,
    VoidCallback? onOther,
  }) {
    List<Widget> buttons(BuildContext context) => [
      HyperButton(
        onPressed: () {
          onOther?.call();
          Navigator.pop(context);
        },
        child: Text(other ?? w.cancel),
      ),
      HyperButton.primary(
        onPressed: () {
          if (onAction()) Navigator.pop(context, true);
        },
        child: Text(action),
      ),
    ];
    if (wide) {
      return showHyperDialog<bool>(
        context: context,
        builder: (context) => HyperDialog(
          title: Text(title),
          content: builder(context),
          actions: buttons(context),
        ),
      );
    }
    return showHyperBottomSheet<bool>(
      context: context,
      title: Text(title),
      builder: builder,
      actions: [
        // A sheet has its cross; Cancel would say it twice.
        for (var i = other == null ? 1 : 0; i < 2; i++)
          Builder(builder: (context) => buttons(context)[i]),
      ],
    );
  }

  /// A dialog with wheels, turned to [at] at first: what they were turned to,
  /// or null when it was left without.
  Future<List<int>?> turnWheels({
    required String title,
    required List<int> at,
    required List<HyperWheelColumn> Function(List<int> at) columns,
    bool isLarge = false,
  }) => showHyperDialog<List<int>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, turn) {
        final wheels = columns(at);
        // A shorter month takes the day back to its last.
        final to = [
          for (final (i, wheel) in wheels.indexed)
            math.min(at[i], wheel.itemCount - 1),
        ];
        return HyperDialog(
          title: Text(title),
          content: HyperWheelPicker(
            semanticLabel: title,
            isLarge: isLarge,
            columns: wheels,
            selection: to,
            onChanged: (next) => turn(() => at = next),
          ),
          actions: [
            HyperButton(
              onPressed: () => Navigator.pop(context),
              child: Text(w.cancel),
            ),
            HyperButton.primary(
              onPressed: () => Navigator.pop(context, to),
              child: Text(RawWidgetsLocalizations.of(context).doneButtonLabel),
            ),
          ],
        );
      },
    ),
  );

  // How wide a column to read or fill in is in [whole].
  double column(double whole) => math.min(whole - 2 * margin, _reading);

  /// A page: its title, large on a phone, and [body] under it, given the width
  /// of its column: [whole] is all there is, for panes side by side.
  Widget screen({
    required String title,
    String? largeTitle,
    String? subtitle,
    Widget? leading,
    List<Widget> actions = const [],
    Widget? searchField,
    bool pane = false,
    bool reading = false,
    bool whole = false,
    bool small = false,
    required List<Widget> Function(double width) slivers,
    Key? pageKey,
  }) => LayoutBuilder(
    builder: (context, box) {
      final pad = MediaQuery.paddingOf(context);
      final widest = reading
          ? _reading
          : whole
          ? double.infinity
          : hyperPageWidth;
      final width = math.min(
        box.maxWidth - pad.horizontal - 2 * margin,
        widest,
      );
      return CustomScrollView(
        key: pageKey ?? PageStorageKey(_under ?? c.place),
        slivers: [
          HyperSliverAppBar(
            title: Text(title),
            largeTitle: largeTitle == null ? null : Text(largeTitle),
            subtitle: subtitle == null ? null : Text(subtitle),
            searchField: searchField,
            leading: leading,
            actions: actions,
            centerTitle: !pane,
            isLarge: small ? false : null,
            maxWidth: widest,
          ),
          HyperSliverPage(
            maxWidth: widest,
            sliver: SliverMainAxisGroup(slivers: slivers(width)),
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
        child: Center(child: HyperSpinner(size: 28)),
      ),
    ),
    DataState.error => HyperStatusView(
      icon: HyperIcons.warning,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        HyperButton(
          size: HyperButtonSize.medium,
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
  };

  Widget face(String person, {double size = 40}) => ExcludeSemantics(
    child: HyperAvatar(
      initials: _initials(c.personName(person)),
      size: size,
      style: HyperStyle(
        backgroundColor: WidgetStatePropertyAll(_faceColors[person]),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return SafeArea(
          child: Center(
            child: HyperStatusView(
              icon: HyperIcons.user,
              title: Text(w.signedOut),
              actions: [
                HyperButton.primary(
                  size: HyperButtonSize.medium,
                  onPressed: () => c.signIn(true),
                  child: Text(w.returnToStudio),
                ),
              ],
            ),
          ),
        );
      }
      if (c.place != _shown) {
        _under = !wide && c.draft != null && _shown == Place.today
            ? _shown
            : null;
        _shown = c.place;
      } else if (c.draft == null) {
        _under = null;
      }
      // A phone's bar has no place for Settings: it opens from Today.
      final places = [
        for (final place in _places)
          if (wide || Place.bar.contains(place.$1)) place,
      ];
      final open = _under ?? c.place;
      final here = wide ? open : open.inBar;
      final shell = HyperScaffold(
        destinations: [
          for (final (place, icon, sideIcon) in places)
            HyperDestination(
              icon: HyperIcon(icon),
              sideIcon: HyperIcon(sideIcon),
              label: wide ? w.place(place) : w.placeShort(place),
            ),
        ],
        selectedIndex: places.indexWhere((place) => place.$1 == here),
        onDestinationSelected: (i) => go(places[i].$1),
        showNavigation:
            c.draft == null &&
            c.openedProject == null &&
            !c.selecting &&
            c.place != Place.settings,
        floatingAction: HyperFloatingActionButton(
          icon: const HyperIcon(HyperIcons.add),
          semanticLabel: w.newTask,
          onPressed: create,
        ),
        backdrop: open != Place.today
            ? null
            : theme.colors.isDark
            ? _darkSky
            : _lightSky,
        // The same on every page; a page has its own at its top.
        sideActions: [
          HyperMenu(
            semanticLabel: w.actions,
            entries: [
              HyperMenuEntry(label: w.newTask, onPressed: create),
              HyperMenuEntry(
                label: w.commands,
                shortcut: stintShortcut(context, LogicalKeyboardKey.keyK),
                onPressed: palette,
              ),
            ],
            builder: (_, anchor) => HyperIconButton.plain(
              icon: const HyperIcon(HyperIcons.more),
              semanticLabel: w.actions,
              onPressed: anchor.toggle,
            ),
          ),
        ],
        sideChildren: [
          HyperSectionHeader(title: Text(w.projects)),
          for (final project in projects)
            HyperSideItem(
              icon: _projectTile(project.id),
              label: c.projectName(project.id),
              badge: switch (c.openTasks
                  .where((t) => t.project == project.id)
                  .length) {
                0 => null,
                final open => w.number(open),
              },
              selected:
                  c.place == Place.projects && c.openedProject == project.id,
              onPressed: () async {
                if (await mayLeave() && mounted) c.showProject(project.id);
              },
            ),
        ],
        body: KeyedSubtree(
          key: page,
          child: StintPane.body(
            child: switch (c.place) {
              Place.today => today(),
              Place.tasks => tasks(),
              Place.projects => projectsPlace(),
              Place.time => time(),
              Place.assistant => assistant(),
              Place.settings => settings(),
            },
          ),
        ),
      );
      return HyperTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            HyperTourStep(
              target: spot,
              side: side,
              title: Text(w.tour[i].$1),
              body: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: shell,
      );
    },
  );
}

Widget _projectTile(String project) {
  final (color, icon) =
      _projectTiles[project] ?? (const Color(0xFF17B26A), HyperIcons.folder);
  return HyperTile(icon: HyperIcon(icon), color: color);
}

String _initials(String name) => name
    .split(' ')
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part.characters.first.toUpperCase())
    .join();

// The first line of a card with rows: its name and a figure at its end.
class _CardHead extends StatelessWidget {
  const _CardHead(this.title, {this.end, this.over = false});
  final String title;
  final String? end;

  /// Whether [end] tells of more than was planned.
  final bool over;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    final type = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(header: true, child: Text(title, style: type.bodyStrong)),
          if (end case final words?)
            Text(
              words,
              style: type.secondary.copyWith(
                color: over ? theme.colors.warning : null,
              ),
            ),
        ],
      ),
    );
  }
}

// A section of a page as a card: its name and a figure at its end, then
// [child]; [rows] reach from edge to edge.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    this.end,
    this.over = false,
    this.rows = false,
    required this.child,
  });
  final String title;
  final String? end;

  /// Whether [end] tells of more than was planned.
  final bool over;
  final bool rows;
  final Widget child;

  @override
  Widget build(BuildContext context) => HyperCard(
    style: const HyperStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _CardHead(title, end: end, over: over),
        if (rows)
          child
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: child,
          ),
      ],
    ),
  );
}
