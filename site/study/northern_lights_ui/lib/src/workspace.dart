part of '../stint_northern_lights.dart';

const _places = [
  AuroraIcons.home,
  AuroraIcons.check,
  AuroraIcons.folder,
  AuroraIcons.clock,
  AuroraIcons.settings,
];

// The widest a page's content grows, and a column to read or fill in.
const double _measure = 1160;
const double _reading = 640;

// The room between two panels.
const double _gap = 12;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => AuroraToaster(child: pane));

  StintController get c => widget.model;
  StintWords get w => c.words;
  AuroraThemeData get theme => AuroraTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  bool deciding = false;

  double get em => MediaQuery.textScalerOf(context).scale(14) / 14;
  bool get large => em >= 1.2;
  bool get phone => MediaQuery.sizeOf(context).width < 600;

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

  double get margin => phone ? 14 : 24;

  /// A page: its title and what is done on it, over [body].
  Widget screen(
    String title,
    Widget Function(double width) body, {
    String? over,
    String? count,
    List<Widget> actions = const [],
    double measure = _measure,
  }) => LayoutBuilder(
    builder: (context, box) {
      final width = math.min(box.maxWidth - 2 * margin, measure);
      final pad = MediaQuery.paddingOf(context);
      return ListView(
        // Each page keeps its own place.
        key: PageStorageKey(c.place),
        padding: EdgeInsets.fromLTRB(
          (box.maxWidth - width) / 2,
          pad.top + (phone ? 20 : 26),
          (box.maxWidth - width) / 2,
          pad.bottom + 32,
        ),
        children: [
          _Head(title: title, over: over, count: count, actions: actions),
          SizedBox(height: phone ? 16 : 20),
          body(width),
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
    DataState.error => _Empty(
      icon: AuroraIcons.warning,
      title: w.loadError,
      message: w.retryHelp,
      action: AuroraButton(
        onPressed: c.refresh,
        child: Text(RawWidgetsLocalizations.of(context).retryButtonLabel),
      ),
    ),
  };

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: c,
    builder: (ctx, _) {
      if (!c.signedIn) {
        return SafeArea(
          child: Center(
            child: _Empty(
              icon: AuroraIcons.user,
              title: w.signedOut,
              action: AuroraButton.primary(
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ),
          ),
        );
      }
      final me = c.personName('maya');
      final bar =
          AuroraScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
          RawNavigationMode.bar;
      return AuroraScaffold(
        destinations: [
          for (final p in Place.values)
            AuroraDestination(
              icon: AuroraIcon(_places[p.index]),
              label: switch (p) {
                Place.time when bar => w.timeShort,
                Place.settings when bar => w.settingsShort,
                _ => w.place(p),
              },
            ),
        ],
        selectedIndex: c.place.index,
        onDestinationSelected: (i) => go(Place.values[i]),
        showNavigation: c.draft == null && c.openedProject == null,
        header: Padding(
          padding: const EdgeInsetsDirectional.only(start: 11),
          child: Text('Stint', style: theme.textTheme.title),
        ),
        footer: AuroraListTile(
          leading: AuroraAvatar(initials: _initials(me), size: 30),
          title: Text(me),
          subtitle: Text(w.teamName),
          onTap: () => go(Place.settings),
        ),
        body: StintPane.body(
          child: switch (c.place) {
            Place.today => today(),
            Place.tasks => tasks(),
            Place.settings => settings(),
            Place.projects || Place.time => screen(
              w.place(c.place),
              (_) => _Empty(
                icon: _places[c.place.index],
                title: w.place(c.place),
                message: 'This page is not built yet.',
              ),
            ),
          },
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
              if (over case final line?) ...[
                Text(line, style: type.body.copyWith(color: c.inkMuted)),
                const SizedBox(height: 2),
              ],
              Semantics(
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
              ),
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
    this.rows = false,
    required this.child,
  });
  final String title;
  final String? aside;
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
                      fontFeatures: const [FontFeature.tabularFigures()],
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

// What a page says when it has nothing to show.
class _Empty extends StatelessWidget {
  const _Empty({
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final AuroraIconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AuroraIcon(icon, size: 26, color: theme.colors.inkMuted),
          const SizedBox(height: 14),
          Text(
            title,
            style: theme.textTheme.heading,
            textAlign: TextAlign.center,
          ),
          if (message case final words?) ...[
            const SizedBox(height: 4),
            Text(
              words,
              style: theme.textTheme.body.copyWith(
                color: theme.colors.inkMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (action case final button?) ...[
            const SizedBox(height: 18),
            button,
          ],
        ],
      ),
    );
  }
}
