part of '../stint_backlit.dart';

const _places = [
  BacklitIcons.home,
  BacklitIcons.check,
  BacklitIcons.folder,
  BacklitIcons.clock,
  BacklitIcons.settings,
];

// The widest a page's content grows, and a column to read or fill in.
const double _measure = 1160;
const double _reading = 640;

// The room between two sections of a page, which stand on the wall itself, and
// between its two columns.
const double _gap = 46;
const double _gutter = 64;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => BacklitToaster(child: pane));

  StintController get c => widget.model;
  StintWords get w => c.words;
  BacklitThemeData get theme => BacklitTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  bool deciding = false;

  // The assistant's place: its page is not built yet.
  bool assistant = false;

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
      final choice = await showBacklitDialog<bool>(
        context: context,
        builder: (ctx) => BacklitDialog(
          title: Text(w.dirty),
          content: Text(w.leaveMessage),
          actions: [
            BacklitButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            BacklitButton(
              isDestructiveAction: true,
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(w.discard),
            ),
            BacklitButton.primary(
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
    if (!mounted) return;
    setState(() => assistant = false);
    c.navigate(place);
  }

  Future<void> ask() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) setState(() => assistant = true);
  }

  Future<void> open(Task task) async {
    if (c.draft?.task.id != task.id && await mayLeave() && mounted) {
      c.openTask(task);
    }
  }

  Future<void> create() async {
    if (!await mayLeave() || !mounted) return;
    if (assistant) setState(() => assistant = false);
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
      showBacklitToast(notices.forDetail(context), Text(w.saved));
    }
  }

  double get margin => phone ? 16 : 44;
  double get gap => phone ? 34 : _gap;

  /// A page: its title and what is done on it, over [body].
  Widget screen(
    String title,
    Widget Function(double width) body, {
    VoidCallback? back,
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
          pad.top + (phone ? 22 : 34),
          (box.maxWidth - width) / 2,
          pad.bottom + 56,
        ),
        children: [
          _Head(
            title: title,
            back: back,
            over: over,
            count: count,
            actions: actions,
          ),
          SizedBox(height: phone ? 22 : 28),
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
        child: Center(child: BacklitSpinner(size: 28)),
      ),
    ),
    DataState.error => _Empty(
      icon: BacklitIcons.warning,
      title: w.loadError,
      message: w.retryHelp,
      action: BacklitButton(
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
              icon: BacklitIcons.user,
              title: w.signedOut,
              action: BacklitButton.primary(
                onPressed: () => c.signIn(true),
                child: Text(w.returnToStudio),
              ),
            ),
          ),
        );
      }
      final me = c.personName('maya');
      final bar =
          BacklitScaffold.modeFor(MediaQuery.sizeOf(ctx).width) ==
          RawNavigationMode.bar;
      // On a phone the bar holds five: the assistant takes the place of
      // Settings, which opens from the top of Today.
      final stops = <Place?>[
        Place.today,
        Place.tasks,
        Place.projects,
        Place.time,
        null,
        if (!bar) Place.settings,
      ];
      final here = assistant ? null : c.place;
      return BacklitScaffold(
        destinations: [
          for (final p in stops)
            BacklitDestination(
              icon: BacklitIcon(
                p == null ? BacklitIcons.chat : _places[p.index],
              ),
              label: switch (p) {
                null => _assistant(w.language),
                _ => w.place(p),
              },
            ),
        ],
        selectedIndex: stops.contains(here) ? stops.indexOf(here) : 0,
        onDestinationSelected: (i) => switch (stops[i]) {
          final place? => go(place),
          null => ask(),
        },
        showNavigation: c.draft == null && c.openedProject == null,
        header: Padding(
          padding: const EdgeInsetsDirectional.only(start: 14),
          child: Row(
            children: [
              const BacklitIcon(BacklitIcons.timer, size: 22),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  'Stint',
                  style: theme.textTheme.title,
                  softWrap: false,
                ),
              ),
            ],
          ),
        ),
        footer: BacklitListTile(
          leading: BacklitAvatar(initials: _initials(me), size: 30),
          title: Text(me),
          subtitle: Text(w.teamName),
          onTap: () => go(Place.settings),
        ),
        body: StintPane.body(
          child: switch (c.place) {
            _ when assistant => screen(
              _assistant(w.language),
              (_) => _Empty(
                icon: BacklitIcons.chat,
                title: _assistant(w.language),
                message: 'This page is not built yet.',
              ),
            ),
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
// A page that goes out softly into the wall over the buttons at its foot.
class _FadedFoot extends StatelessWidget {
  const _FadedFoot({required this.on, required this.child});
  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wall = BacklitTheme.of(context).colors.wall;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (on)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 28,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [wall, wall.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Head extends StatelessWidget {
  const _Head({
    required this.title,
    this.back,
    this.over,
    this.count,
    this.actions = const [],
  });
  final String title;
  final VoidCallback? back;
  final String? over, count;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final type = BacklitTheme.of(context).textTheme;
    final c = BacklitTheme.of(context).colors;
    final name = Semantics(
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
    if (back case final leave?) {
      // The arrow stands on the page's edge, its round face past it.
      return _Outset(
        start: 11,
        child: Row(
          children: [
            BacklitIconButton.plain(
              icon: const BacklitIcon(BacklitIcons.back),
              semanticLabel: RawWidgetsLocalizations.of(context)
                  .backButtonTooltip,
              onPressed: leave,
            ),
            const SizedBox(width: 6),
            Expanded(child: name),
          ],
        ),
      );
    }
    final line = over == null
        ? null
        : Text(over!, style: type.body.copyWith(color: c.inkMuted));
    final buttons = Wrap(spacing: 14, runSpacing: 14, children: actions);
    // On a phone what stands over the title shares its line with the actions,
    // so that a long title keeps the whole width.
    final narrow = MediaQuery.sizeOf(context).width < 600;
    final split = narrow && line != null && actions.isNotEmpty;
    // Where large text has no room for both, the actions go under the words.
    Widget beside(Widget words, {required WrapCrossAlignment across}) =>
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: across,
            spacing: 8,
            runSpacing: 12,
            children: [words, if (actions.isNotEmpty) buttons],
          ),
        );
    if (split) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 6,
        children: [
          beside(line, across: WrapCrossAlignment.center),
          name,
        ],
      );
    }
    return beside(
      line == null
          ? name
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 3,
              children: [line, name],
            ),
      across: line == null ? WrapCrossAlignment.center : WrapCrossAlignment.end,
    );
  }
}

// The assistant's name.
String _assistant(StintLanguage language) => switch (language) {
  StintLanguage.en => 'Assistant',
  StintLanguage.ar => 'المساعد',
  StintLanguage.zh => '助手',
  StintLanguage.es => 'Asistente',
};

// A section of a page, on the wall itself: its title and a word at the title's
// end, then rows whose words stand on the title's edge.
class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.title,
    this.aside,
    this.rows = false,
    this.fills = false,
    required this.child,
  });
  final String title;
  final String? aside;
  final bool rows;

  /// Whether what it holds takes the rest of a height that is given.
  final bool fills;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Large text takes a line each.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: theme.textTheme.heading),
            ),
            if (aside case final words?)
              Text(words, style: theme.textTheme.secondary),
          ],
        ),
        SizedBox(height: rows ? 10 : 18),
        if (rows)
          _Outset(start: _row, end: _row, child: child)
        else if (fills)
          Expanded(child: child)
        else
          child,
      ],
    );
  }
}

// How far a row's panel reaches past its words.
const double _row = 14;

// What a page says when it has nothing to show.
class _Empty extends StatelessWidget {
  const _Empty({
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });
  final BacklitIconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = BacklitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 56),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BacklitIcon(icon, size: 28, color: theme.colors.inkMuted),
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
