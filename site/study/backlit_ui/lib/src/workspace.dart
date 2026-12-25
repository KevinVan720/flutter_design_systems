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

// The list beside its detail.
const double _listWidth = 424;

class _WorkspaceState extends State<_Workspace> {
  // The list's and the open task's notices, each in its pane side by side.
  late final notices = PaneNotices((pane) => BacklitToaster(child: pane));

  StintController get c => widget.model;
  StintWords get w => c.words;
  BacklitThemeData get theme => BacklitTheme.of(context);
  final search = TextEditingController();
  final taskNavigator = GlobalKey<NavigatorState>();
  final projectNavigator = GlobalKey<NavigatorState>();

  // Projects and Team are two pages with one control over them: under this key
  // it goes from one to the other, so that its light moves with it.
  final projectTabs = GlobalKey();
  late final projectTree = ProjectTree(c, BacklitTreeController<String>.new);
  late final budget = BudgetText(c);
  bool deciding = false;

  // The assistant's place: its page is not built yet.
  bool assistant = false;

  // What the tour points at on Today.
  final timerSpot = GlobalKey(),
      planSpot = GlobalKey(),
      weekSpot = GlobalKey(),
      commandSpot = GlobalKey();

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

  Future<void> takeTour() async {
    await go(Place.today);
    if (mounted && c.place == Place.today) c.startTour();
  }

  void palette() {
    if (!c.signedIn || deciding) return;
    showBacklitCommandPalette(
      context,
      hintText: w.findCommand,
      commands: [
        for (final p in Place.values)
          BacklitCommand(
            label: w.place(p),
            icon: BacklitIcon(_places[p.index]),
            onPressed: () => go(p),
          ),
        BacklitCommand(
          label: w.newTask,
          icon: const BacklitIcon(BacklitIcons.add),
          onPressed: create,
        ),
        BacklitCommand(
          label: w.addEntry,
          icon: const BacklitIcon(BacklitIcons.timer),
          onPressed: addTime,
        ),
        BacklitCommand(
          label: w.takeTour,
          icon: const BacklitIcon(BacklitIcons.info),
          onPressed: takeTour,
        ),
        if (c.draft != null)
          BacklitCommand(
            label: w.save,
            icon: const BacklitIcon(BacklitIcons.check),
            shortcut: stintShortcut(context, LogicalKeyboardKey.keyS),
            onPressed: save,
          ),
      ],
    );
  }

  /// Opens the command list. A phone has no keyboard to press K on, so its
  /// name there is without the keys.
  Widget get command => BacklitTooltip(
    message: phone
        ? w.commands
        : '${w.commands}  ${stintShortcut(context, LogicalKeyboardKey.keyK)}',
    child: BacklitIconButton.plain(
      icon: const BacklitIcon(BacklitIcons.search),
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
      return showBacklitBottomSheet<T>(
        context: context,
        title: Text(title),
        builder: builder,
        actions: actions?.call(([result]) => root.pop(result)) ?? const [],
      );
    }
    return showBacklitDialog<T>(
      context: context,
      builder: (ctx) {
        final own =
            actions?.call(([result]) => Navigator.pop(ctx, result)) ??
            const <Widget>[];
        return BacklitDialog(
          title: Text(title),
          content: builder(ctx),
          actions: [
            if (own.length > 1) ...own.take(own.length - 1),
            BacklitButton.text(
              onPressed: () => Navigator.pop(ctx),
              child: Text(w.cancel),
            ),
            if (own.isNotEmpty) own.last,
          ],
        );
      },
    );
  }

  double get margin => phone ? 16 : 44;
  double get gap => phone ? 34 : _gap;

  /// A page: its title and what is done on it, over [body] and, where there
  /// are many, [rows]: a sliver that builds those in view.
  Widget screen(
    String title,
    Widget Function(double width) body, {
    VoidCallback? back,
    String? over,
    String? count,
    List<Widget> actions = const [],
    double measure = _measure,
    Widget? rows,
  }) => LayoutBuilder(
    builder: (context, box) {
      final width = math.min(box.maxWidth - 2 * margin, measure);
      final pad = MediaQuery.paddingOf(context);
      final side = (box.maxWidth - width) / 2;
      final foot = pad.bottom + 56;
      return CustomScrollView(
        // Each page keeps its own place.
        key: PageStorageKey(c.place),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              side,
              pad.top + (phone ? 22 : 34),
              side,
              rows == null ? foot : 0,
            ),
            sliver: SliverList.list(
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
        child: Center(child: BacklitSpinner(size: 28)),
      ),
    ),
    DataState.error => BacklitStatusView(
      icon: BacklitIcons.warning,
      title: Text(w.loadError),
      message: Text(w.retryHelp),
      actions: [
        BacklitButton(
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
            child: BacklitStatusView(
              icon: BacklitIcons.user,
              title: Text(w.signedOut),
              actions: [
                BacklitButton.primary(
                  onPressed: () => c.signIn(true),
                  child: Text(w.returnToStudio),
                ),
              ],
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
      return BacklitTour(
        steps: [
          for (final (i, (spot, side)) in [
            (timerSpot, RawPopoverSide.below),
            (planSpot, RawPopoverSide.above),
            (weekSpot, RawPopoverSide.above),
            (commandSpot, RawPopoverSide.below),
          ].indexed)
            BacklitTourStep(
              target: spot,
              side: side,
              title: Text(w.tour[i].$1),
              body: Text(w.tour[i].$2),
            ),
        ],
        step: c.tourStep,
        onStepChanged: c.showTourStep,
        child: BacklitScaffold(
          destinations: [
            for (final p in stops)
              BacklitDestination(
                icon: BacklitIcon(
                  p == null ? BacklitIcons.chat : _places[p.index],
                ),
                label: switch (p) {
                  null => _assistant(w.language),
                  _ => bar ? w.placeShort(p) : w.place(p),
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
                (_) => BacklitStatusView(
                  icon: BacklitIcons.chat,
                  title: Text(_assistant(w.language)),
                  message: const Text('This page is not built yet.'),
                ),
              ),
              Place.today => today(),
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
    start: 11,
    child: Row(
      children: [
        BacklitIconButton.plain(
          icon: BacklitIcon(pushed ? BacklitIcons.back : BacklitIcons.close),
          semanticLabel: RawWidgetsLocalizations.of(context).backButtonTooltip,
          onPressed: onClose,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: BacklitTheme.of(context).textTheme.title),
          ),
        ),
        if (end case final end?) ...[const SizedBox(width: 12), end],
      ],
    ),
  );
}
