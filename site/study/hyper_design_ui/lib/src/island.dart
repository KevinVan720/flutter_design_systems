part of '../stint_hyper_design.dart';

/// What runs, on every page but Today, which says it itself: black pieces at the
/// top, as the phone's own island shows them. The timer has the long one, the
/// agents at work the short one beside it, and a press opens what it holds.
class _Island extends StatelessWidget {
  const _Island({this.short = false});

  /// Whether there is room for one piece alone.
  final bool short;

  static const double _height = 34;

  /// The room it takes over a phone's page.
  static const double room = _height + 14;

  /// The agents at work.
  static List<AtWork> _agents(StintCrew crew) => [
    for (final now in crew.atWork)
      if (_agentSigns.containsKey(now.who)) now,
  ];

  /// Whether something runs that [host]'s page doesn't say itself.
  static bool shows(_WorkspaceState host) =>
      host.c.place != Place.today &&
      host.c.state == DataState.ready &&
      (host.timer.task != null && host.c.data.timer != null ||
          _agents(host.crew).isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final host = context.host, crew = context.crew, c = crew.c, w = c.words;
    final task = c.data.timer == null ? null : host.timer.task;
    final agents = _agents(crew);
    return _Grows(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (task != null)
            _Piece(
              // Its picture is the project's.
              label: [
                w.runningTimer,
                c.projectName(task.project),
              ].join(w.listSeparator),
              // As long as the phone's own; a tablet's has the line of the places.
              least: context.workspace.phone || host.beside ? 146 : 0,
              content: (context, close) => _TimerCard(task, close: close),
              children: [
                _ProjectTile(task.project, size: 22),
                const Spacer(),
                const _Elapsed(small: true),
              ],
            ),
          if (agents.isNotEmpty && !(short && task != null))
            _Piece(
              label: [
                w.atWorkNow,
                for (final now in agents) crew.shortName(now.who),
              ].join(w.listSeparator),
              content: (context, close) => _AgentsCard(close: close),
              children: [
                const HyperWorkMark(state: HyperWorkState.working, size: 18),
                Text(w.number(agents.length)),
              ],
            ),
        ],
      ),
    );
  }
}

/// Comes out of the window's edge.
class _Grows extends StatelessWidget {
  const _Grows({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: rawReduceMotionOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 420),
    curve: Curves.easeOutBack,
    builder: (context, t, child) => Transform.scale(
      scale: .5 + .5 * t,
      alignment: Alignment.topCenter,
      child: Opacity(opacity: t.clamp(0, 1), child: child),
    ),
    child: child,
  );
}

/// A black piece that opens a card of what it holds.
class _Piece extends StatelessWidget {
  const _Piece({
    required this.label,
    required this.children,
    required this.content,
    this.least = 0,
  });

  final String label;
  final List<Widget> children;
  final Widget Function(BuildContext context, VoidCallback close) content;
  final double least;

  static const _black = Color(0xFF000000), _lifted = Color(0xFF202022);

  @override
  Widget build(BuildContext context) {
    // Black on a black page wouldn't be seen.
    final fill = context.colors.isDark ? _lifted : _black;
    final night = HyperThemeData.dark(
      feel: context.look.feel,
      density: context.look.density,
    );
    return HyperPopover(
      semanticLabel: label,
      width: 344,
      style: HyperStyle(backgroundColor: WidgetStatePropertyAll(fill)),
      content: (context, close) => HyperTheme(
        data: night,
        child: Builder(
          builder: (context) => DefaultTextStyle.merge(
            style: TextStyle(color: night.colors.ink),
            child: _On(_Ground.card, child: content(context, close)),
          ),
        ),
      ),
      builder: (context, anchor) => RawButton(
        onPressed: anchor.toggle,
        expanded: anchor.isOpen,
        semanticLabel: label,
        excludeSemantics: true,
        builder: (context, states, _) => RawTapTargetPadding(
          child: HyperSurface(
            states: states,
            face: HyperFace(
              fill: fill,
              radius: 100,
              line: states.contains(WidgetState.focused) ? 1 : 0,
            ),
            child: HyperTheme(
              data: night,
              // It is as high as the phone's own, whatever the text.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: least,
                    minHeight: _Island._height,
                    maxHeight: _Island._height,
                  ),
                  child: IntrinsicWidth(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        8,
                        0,
                        12,
                        0,
                      ),
                      child: DefaultTextStyle(
                        style: night.textTheme.control.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        child: Row(spacing: 7, children: children),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The running timer, opened from the island: what it runs on, how long, and
/// the way to stop it from any page.
class _TimerCard extends StatelessWidget {
  const _TimerCard(this.task, {required this.close});

  final Task task;
  final VoidCallback close;

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final type = context.look.textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: 12,
          children: [
            _ProjectTile(task.project, size: 40),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(w.text(task.title), style: type.bodyStrong),
                  Text(c.projectName(task.project), style: type.secondary),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: _Elapsed(size: 56),
        ),
        const SizedBox(height: 14),
        StintPair(
          spacing: 10,
          runSpacing: 10,
          first: HyperButton(
            size: HyperButtonSize.medium,
            onPressed: () {
              close();
              host.go(Place.today);
            },
            child: Text(w.today),
          ),
          second: HyperButton.primary(
            size: HyperButtonSize.medium,
            onPressed: () {
              close();
              c.stopTimer();
            },
            child: Text(w.stopTimer),
          ),
        ),
      ],
    );
  }
}

/// The agents at work, opened from the island: each with its task and how far
/// it is.
class _AgentsCard extends StatelessWidget {
  const _AgentsCard({required this.close});

  final VoidCallback close;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: context.crew,
    builder: (context, _) {
      final host = context.host, crew = context.crew, c = crew.c, w = c.words;
      final kit = context.kit;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(w.atWorkNow, style: kit.text(context).heading),
          ),
          const SizedBox(height: 4),
          for (final now in _Island._agents(crew))
            if (c.data.tasks.where((t) => t.id == now.task).firstOrNull
                case final task?)
              kit.atWork(
                context,
                who: now.who,
                title: w.text(task.title),
                facts: [
                  crew.shortName(now.who),
                  if (now.of case final of?) w.countOf(now.done!, of),
                ].join(w.dot),
                time: _AtWork.since(context, now),
                onPressed: () {
                  close();
                  host.open(task);
                },
              ),
        ],
      );
    },
  );
}
