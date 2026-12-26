part of '../stint_one_design.dart';

// The places with their icons, at rest and open.
const _places = [
  (Place.today, OneIcons.homeOutline, OneIcons.home),
  (Place.tasks, OneIcons.checklistOutline, OneIcons.checklist),
  (Place.projects, OneIcons.folderOutline, OneIcons.folder),
  (Place.time, OneIcons.clock, OneIcons.clockFilled),
  (Place.assistant, OneIcons.chatOutline, OneIcons.chat),
  (Place.settings, OneIcons.settingsOutline, OneIcons.settings),
];

// The projects' own colours.
const _projectColors = {
  'studio': Color(0xFF3979FF),
  'guide': Color(0xFF2BB3A3),
  'workshops': Color(0xFFF08A3C),
  'signs': Color(0xFF6F59F9),
  'fair': Color(0xFFE8A317),
};

const _faceColors = {
  'maya': Color(0xFF3979FF),
  'sam': Color(0xFFE8641E),
  'noor': Color(0xFF6F59F9),
  'inez': Color(0xFF2AA568),
  'leo': Color(0xFFE8A317),
};

// The room between two cards, and how wide a column to read or fill in is.
const double _gap = 20;
const double _reading = OnePage.forms;

// The list beside its detail.
const double _listWidth = 430;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => OneToaster(child: pane));

  StintController get c => widget.model;
  StintWords get w => c.words;
  OneThemeData get theme => OneTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();
  final settingsNavigator = GlobalKey<NavigatorState>();
  final phoneNavigator = GlobalKey<NavigatorState>();
  final setting = _OpenSetting();

  // What is sought in Settings.
  final sought = TextEditingController();

  // Projects and Team are two pages with one control over them: under this key
  // it goes from one to the other, so that its pill moves with it.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, OneTreeController<String>.new);
  late final budget = BudgetText(c);
  bool deciding = false;

  // On a phone the search has a page of its own, with the field at its foot; it
  // stays open while there is something in the field.
  bool _asksSearch = false;
  bool get _seeks =>
      !wide &&
      _base == Place.tasks &&
      (_asksSearch || c.filters.search.isNotEmpty);

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();

  // The place under all that is open on a phone: Settings, and a task called from
  // another place, lie over it.
  late Place _base = c.place.inBar;

  double get em => MediaQuery.textScalerOf(context).scale(14) / 14;
  bool get large => em >= 1.2;
  bool get wide => MediaQuery.sizeOf(context).width >= oneWideWidth;

  // A page's sides.
  double get margin => wide ? 20 : 10;

  // What stands open over its list on a phone: it goes back as a page does,
  // whatever closed it.
  String? _openTask, _openProject;
  _Setting? _openSetting;
  bool _leaves = false;

  @override
  void initState() {
    super.initState();
    c.addListener(_follow);
    setting.addListener(_follow);
    _follow();
  }

  void _follow() {
    final task = c.draft?.task.id;
    final closed = _openTask != null && task == null;
    if (closed) _goBack(taskNavigator);
    _openTask = task;
    if (closed && !wide && !_leaves && c.place == Place.tasks) {
      // Back to where it was called from.
      if (_base != Place.tasks) c.navigate(_base);
    } else if (c.place != Place.settings &&
        (task == null || c.place != Place.tasks)) {
      if (_base != c.place) _asksSearch = false;
      _base = c.place;
    }
    final project = c.openedProject;
    if (_openProject != null && project == null) _goBack(projectNavigator);
    _openProject = project;
    final page = setting.value;
    if (_openSetting != null && page == null) _goBack(settingsNavigator);
    _openSetting = page;
  }

  void _goBack(GlobalKey<NavigatorState> pages) {
    // On the way to another place there is nothing to see of it.
    if (_leaves) return;
    final navigator = pages.currentState;
    if (navigator != null && navigator.canPop()) navigator.pop();
  }

  @override
  void dispose() {
    c.removeListener(_follow);
    search.dispose();
    sought.dispose();
    setting.dispose();
    projectTree.dispose();
    budget.dispose();
    super.dispose();
  }

  Future<bool> mayLeave() async {
    if (c.draft?.dirty != true) return true;
    if (deciding) return false;
    deciding = true;
    try {
      final choice = await showOneDialog<bool>(
        context: context,
        builder: (ctx) => OneDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            OneButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            OneButton(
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
    _leaves = true;
    if (c.draft != null) {
      c.openTask(null);
      await WidgetsBinding.instance.endOfFrame;
    }
    if (mounted) c.navigate(place);
    _leaves = false;
  }

  Future<void> open(Task task) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      c.openTask(task);
    }
  }

  Future<void> create() async {
    if (!await mayLeave() || !mounted) return;
    if (wide && c.place != Place.tasks) c.navigate(Place.tasks);
    c.newTask();
  }

  void save() {
    if (c.signedIn &&
        !deciding &&
        c.place == Place.tasks &&
        c.draft?.dirty == true &&
        c.saveTask()) {
      releaseSaveFocus();
      showOneToast(notices.forDetail(context), Text(w.saved));
    }
  }

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding) return;
    showOneCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final (place, icon, _) in _places)
          OneCommand(
            label: w.place(place),
            icon: OneIcon(icon),
            onPressed: () => go(place),
          ),
        OneCommand(
          label: w.newTask,
          icon: const OneIcon(OneIcons.add),
          onPressed: create,
        ),
        OneCommand(
          label: w.addEntry,
          icon: const OneIcon(OneIcons.timer),
          onPressed: addTime,
        ),
        OneCommand(
          label: w.takeTour,
          icon: const OneIcon(OneIcons.info),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          OneCommand(
            label: w.save,
            icon: const OneIcon(OneIcons.check),
            shortcut: stintShortcut(context, LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// Opens the command list. A phone has no keyboard to press K on, so its
  /// name there is without the keys.
  Widget get command => OneTooltip(
    message: wide
        ? '${w.commands}  ${stintShortcut(context, LogicalKeyboardKey.keyK)}'
        : w.commands,
    child: OneIconButton.plain(
      icon: const OneIcon(OneIcons.search),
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
      OneButton.text(
        onPressed: () {
          onOther?.call();
          Navigator.pop(context);
        },
        child: Text(other ?? w.cancel),
      ),
      OneButton.primary(
        onPressed: () {
          if (onAction()) Navigator.pop(context, true);
        },
        child: Text(action),
      ),
    ];
    if (wide) {
      return showOneDialog<bool>(
        context: context,
        builder: (context) => OneDialog(
          title: Text(title),
          content: builder(context),
          actions: buttons(context),
        ),
      );
    }
    return showOneBottomSheet<bool>(
      context: context,
      title: Text(title),
      // At the title's edge.
      builder: (context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: builder(context),
      ),
      actions: [
        for (var i = 0; i < 2; i++)
          Builder(builder: (context) => buttons(context)[i]),
      ],
    );
  }

  /// A dialog with wheels, turned to [at] at first: what they were turned to,
  /// or null when it was left without.
  Future<List<int>?> turnWheels({
    required String title,
    required List<int> at,
    required List<OneWheelColumn> Function(List<int> at) columns,
    bool isLarge = false,
  }) => showOneDialog<List<int>>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, turn) {
        final wheels = columns(at);
        // A shorter month takes the day back to its last.
        final to = [
          for (final (i, wheel) in wheels.indexed)
            math.min(at[i], wheel.itemCount - 1),
        ];
        return OneDialog(
          title: Text(title),
          content: OneWheelPicker(
            semanticLabel: title,
            isLarge: isLarge,
            columns: wheels,
            selection: to,
            onChanged: (next) => turn(() => at = next),
          ),
          actions: [
            OneButton(
              onPressed: () => Navigator.pop(context),
              child: Text(w.cancel),
            ),
            OneButton.primary(
              onPressed: () => Navigator.pop(context, to),
              child: Text(RawWidgetsLocalizations.of(context).doneButtonLabel),
            ),
          ],
        );
      },
    ),
  );

  // How wide a column to read or fill in is in [whole].
  double column(double whole, [double most = _reading]) =>
      math.min(whole - 2 * margin, most);

  /// A page: its title, large over the empty part, and [slivers] under it,
  /// given the width of their column. [foot] floats over it; [pane]: it stands
  /// beside another one, and is shorter of room.
  Widget screen({
    required String title,
    String? largeTitle,
    String? subtitle,
    Widget? leading,
    List<Widget> actions = const [],
    bool pane = false,
    bool reading = false,
    bool small = false,
    OneGlow? glow,
    required List<Widget> Function(double width) slivers,
    Widget? foot,
    Key? pageKey,
  }) => LayoutBuilder(
    builder: (context, box) {
      final most = reading ? OnePage.forms : OnePage.cards;
      return OnePage(
        key: pageKey ?? PageStorageKey(_here),
        maxWidth: most,
        foot: foot,
        glow: glow,
        appBar: OneSliverAppBar(
          title: Text(title),
          largeTitle: largeTitle == null ? null : Text(largeTitle),
          subtitle: subtitle == null ? null : Text(subtitle),
          leading: leading,
          actions: actions,
          isLarge: small || pane ? false : null,
        ),
        slivers: slivers(column(box.maxWidth, most)),
      );
    },
  );

  void _ask(bool search) => setState(() => _asksSearch = search);

  // The place in the frame with the list or the bar of places.
  Place get _here => wide ? c.place : _base;

  // Whether it is about the one who holds it: such a page has a soft colour.
  bool get _personal => _here == Place.today || _here == Place.assistant;

  Widget dataBody(Widget Function() ready) => switch (c.state) {
    DataState.ready => ready(),
    DataState.loading => Semantics(
      label: w.loading,
      liveRegion: true,
      child: const Padding(
        padding: EdgeInsets.all(48),
        child: Center(child: OneSpinner(size: 28)),
      ),
    ),
    DataState.error => OneStatusView(
      icon: OneIcons.warning,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        OneButton(
          size: OneButtonSize.medium,
          onPressed: c.refresh,
          child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
        ),
      ],
    ),
  };

  Widget face(String person, {double size = 30}) => ExcludeSemantics(
    child: OneAvatar(
      initials: _initials(c.personName(person)),
      size: size,
      style: OneStyle(
        backgroundColor: WidgetStatePropertyAll(_faceColors[person]),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([c, setting]),
    builder: (ctx, _) {
      if (!c.signedIn) {
        return SafeArea(
          child: Center(
            child: OneStatusView(
              icon: OneIcons.user,
              title: Text(w.signedOut),
              actions: [
                OneButton.primary(
                  size: OneButtonSize.medium,
                  onPressed: () => c.signIn(true),
                  child: Text(w.returnToStudio),
                ),
              ],
            ),
          ),
        );
      }
      // Settings opens from Today on a phone, and from the head of the list at
      // a wide window's side.
      final places = [
        for (final place in _places)
          if (Place.bar.contains(place.$1)) place,
      ];
      final open = {for (final p in projects) p.id: c.openTasksIn(p.id)};
      Widget shell(Widget place) => OneScaffold(
        destinations: [
          for (final (place, icon, openIcon) in places)
            OneDestination(
              icon: OneIcon(icon),
              selectedIcon: OneIcon(openIcon),
              badge: wide && place == Place.tasks
                  ? w.number(c.openTasks.length)
                  : null,
              label: wide ? w.place(place) : w.placeShort(place),
            ),
        ],
        selectedIndex: places.indexWhere((place) => place.$1 == _here),
        onDestinationSelected: (i) => go(places[i].$1),
        showNavigation: !c.selecting,
        glow: _personal ? const OneGlow() : null,
        floatingAction: OneFloatingActionButton(
          icon: const OneIcon(OneIcons.add),
          semanticLabel: w.newTask,
          onPressed: create,
        ),
        sideActions: [
          OneTooltip(
            message: w.settings,
            child: OneIconButton.plain(
              icon: const OneIcon(OneIcons.settingsOutline),
              semanticLabel: w.settings,
              onPressed: () => go(Place.settings),
            ),
          ),
        ],
        sideChildren: [
          for (final project in projects)
            OneSideItem(
              icon: _projectIcon(project.id),
              label: c.projectName(project.id),
              badge: w.number(open[project.id]!),
              selected:
                  c.place == Place.projects && c.openedProject == project.id,
              onPressed: () async {
                if (await mayLeave() && mounted) c.showProject(project.id);
              },
            ),
        ],
        body: place,
      );
      return OneTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            OneTourStep(
              target: spot,
              side: side,
              title: Text(w.tour[i].$1),
              body: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: wide
            ? shell(
                StintPane.body(
                  child: switch (c.place) {
                    Place.today => today(),
                    Place.tasks => tasks(),
                    Place.projects => projectsPlace(),
                    Place.time => time(),
                    Place.assistant => assistant(),
                    Place.settings => settings(),
                  },
                ),
              )
            : pages(shell),
      );
    },
  );
}

Widget _projectIcon(String project) => OneIcon(
  OneIcons.folderOutline,
  color: _projectColors[project] ?? const Color(0xFF3979FF),
);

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
    final theme = OneTheme.of(context);
    final type = theme.textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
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
  Widget build(BuildContext context) => OneCard(
    style: const OneStyle(padding: WidgetStatePropertyAll(EdgeInsets.zero)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _CardHead(title, end: end, over: over),
        if (rows)
          child
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
            child: child,
          ),
      ],
    ),
  );
}
