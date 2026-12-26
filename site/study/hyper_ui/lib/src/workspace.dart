part of '../stint_hyper.dart';

// The places, their icon in the bar and in the list at the side.
const _places = [
  (Place.today, HyperIcons.home, HyperIcons.homeOutline),
  (Place.tasks, HyperIcons.checklist, HyperIcons.success),
  (Place.settings, HyperIcons.settings, HyperIcons.settings),
];

// The projects' own colours, as tiles.
const _projectTiles = {
  'studio': (Color(0xFF3482FF), HyperIcons.shop),
  'guide': (Color(0xFF7667F8), HyperIcons.compass),
  'workshops': (Color(0xFFFF6700), HyperIcons.brush),
  'signs': (Color(0xFF17B26A), HyperIcons.flag),
  'fair': (Color(0xFFFFB300), HyperIcons.book),
};

const _faces = {
  'maya': Color(0xFF3482FF),
  'sam': Color(0xFFFF6700),
  'noor': Color(0xFF7667F8),
  'inez': Color(0xFF17B26A),
  'leo': Color(0xFFFFB300),
};

// The room between two cards, and a column to read or fill in.
const double _gap = 12;
const double _reading = 640;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => HyperToaster(child: pane));

  StintController get c => widget.model;
  StintWords get w => c.words;
  HyperThemeData get theme => HyperTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  bool deciding = false;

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

  // How wide a column to read or fill in is in [whole].
  double column(double whole) => math.min(whole - 2 * margin, _reading);

  /// A page: its title, large on a phone, and [body] under it, given the width
  /// of its column.
  Widget screen({
    required String title,
    String? largeTitle,
    String? subtitle,
    Widget? leading,
    List<Widget> actions = const [],
    bool pane = false,
    bool reading = false,
    bool small = false,
    required List<Widget> Function(double width) slivers,
    Key? pageKey,
  }) => LayoutBuilder(
    builder: (context, box) {
      final pad = MediaQuery.paddingOf(context);
      final width = reading ? column(box.maxWidth) : box.maxWidth - 2 * margin;
      final side = (box.maxWidth - width) / 2;
      return CustomScrollView(
        key: pageKey ?? PageStorageKey(_under ?? c.place),
        slivers: [
          HyperSliverAppBar(
            title: Text(title),
            largeTitle: largeTitle == null ? null : Text(largeTitle),
            subtitle: subtitle == null ? null : Text(subtitle),
            leading: leading,
            actions: actions,
            centerTitle: !pane,
            isLarge: small ? false : null,
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 0, side, pad.bottom + 16),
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
    DataState.error => _Empty(
      title: w.loadError,
      message: w.retryHelp,
      action: HyperButton(
        size: HyperButtonSize.medium,
        onPressed: c.refresh,
        child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
      ),
    ),
  };

  Widget face(String person, {double size = 40}) => ExcludeSemantics(
    child: HyperAvatar(
      initials: _initials(c.personName(person)),
      size: size,
      style: HyperStyle(
        backgroundColor: WidgetStatePropertyAll(_faces[person]),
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
            child: _Empty(
              title: w.signedOut,
              action: HyperButton.primary(
                size: HyperButtonSize.medium,
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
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
      final at = _places.indexWhere((p) => p.$1 == c.place);
      return HyperScaffold(
        destinations: [
          for (final (place, icon, sideIcon) in _places)
            HyperDestination(
              icon: HyperIcon(icon),
              sideIcon: HyperIcon(sideIcon),
              label: wide ? w.place(place) : w.placeShort(place),
            ),
        ],
        selectedIndex: math.max(0, at),
        onDestinationSelected: (i) => go(_places[i].$1),
        showNavigation: c.draft == null,
        floatingAction: HyperFloatingActionButton(
          icon: const HyperIcon(HyperIcons.add),
          semanticLabel: w.newTask,
          onPressed: create,
        ),
        sideActions: [
          HyperIconButton.plain(
            icon: const HyperIcon(HyperIcons.add),
            semanticLabel: w.newTask,
            onPressed: create,
          ),
        ],
        sideChildren: [
          HyperSectionHeader(title: Text(w.projects), capitals: false),
          for (final project in projects)
            HyperSideItem(
              icon: _projectTile(project.id),
              label: c.projectName(project.id),
              onPressed: () => c.showProjectTasks(project.id),
            ),
        ],
        body: StintPane.body(
          child: switch (c.place) {
            Place.today => today(),
            Place.settings => settings(),
            _ => tasks(),
          },
        ),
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

// Where there is nothing: a quiet picture, a line and what to do about it.
class _Empty extends StatelessWidget {
  const _Empty({required this.title, this.message, this.action});
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = HyperTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 72),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HyperIcon(
            HyperIcons.sheet,
            size: 56,
            weight: 1.2,
            color: theme.colors.inkOff,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.body.copyWith(color: theme.colors.inkFaint),
          ),
          if (message case final words?)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                words,
                textAlign: TextAlign.center,
                style: theme.textTheme.secondary,
              ),
            ),
          if (action case final button?)
            Padding(padding: const EdgeInsets.only(top: 20), child: button),
        ],
      ),
    );
  }
}

// The first line of a card with rows: its name and a figure at its end.
class _CardHead extends StatelessWidget {
  const _CardHead(this.title, {this.end});
  final String title;
  final String? end;

  @override
  Widget build(BuildContext context) {
    final type = HyperTheme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Semantics(header: true, child: Text(title, style: type.bodyStrong)),
          if (end case final words?) Text(words, style: type.secondary),
        ],
      ),
    );
  }
}
