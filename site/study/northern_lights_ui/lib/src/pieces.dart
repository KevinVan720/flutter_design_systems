part of '../stint_northern_lights.dart';

extension _Night on BuildContext {
  AuroraThemeData get aurora => AuroraTheme.of(this);

  /// For a part the look would light because it is chosen, on or the main one:
  /// nobody is at work in it.
  AuroraStyle get unlit => AuroraEffects.plain.asStyle();
}

/// Whose light there is where a task passes [test]: the agents at work on it right
/// now, and Maya with her timer on. The rest of the team works in grey.
List<String> _skyOver(BuildContext context, bool Function(Task task) test) => [
  for (final now in context.crew.atWork)
    if (now.who == 'maya' || agentOf(now.who) != null)
      if (context.crew.c.data.tasks.any((t) => t.id == now.task && test(t)))
        now.who,
];

/// Each agent has its own colours of the sky; Maya has all of them.
AuroraLights _lightsOf(BuildContext context, List<String> who) {
  final all = context.aurora.lights;
  if (who.contains('maya')) return all;
  return AuroraLights.from([
    for (final one in who)
      ...switch (one) {
        'quill' => [all.green, all.teal, all.sky],
        'tally' => [all.blue, all.violet, all.magenta],
        _ => [all.rose, all.amber, all.magenta],
      },
  ]);
}

/// In here a face only says who: that somebody is at work is said some other way,
/// or it isn't on this.
class _Quiet extends InheritedWidget {
  const _Quiet({required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Quiet>() != null;

  @override
  bool updateShouldNotify(_Quiet oldWidget) => false;
}

/// A grey panel. While an agent is at work in it, or Maya with her timer, their
/// sky comes up from its lower edge and drifts.
class _Panel extends StatelessWidget {
  const _Panel({
    this.sky = const [],
    this.low = false,
    this.floats = false,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
    this.states = const {},
    required this.child,
  });

  /// Whose light is in it.
  final List<String> sky;

  /// One of several: its light stays low.
  final bool low;

  /// It is in the hand, over the page.
  final bool floats;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Set<WidgetState> states;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.aurora, c = theme.colors;
    final plain = theme.effects.light == 0, work = sky.isNotEmpty;
    final over =
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.focused);
    return AuroraSurface(
      states: states,
      effects: theme.effects,
      running: work,
      face: AuroraFace(
        fill: floats
            ? c.float
            : over
            ? c.piece
            : c.panel,
        hairline: work ? (plain ? .3 : .05) : 0,
        radius: radius,
        reach: states.isEmpty ? 0 : 1,
        lift: floats ? 1 : 0,
        lights: work ? _lightsOf(context, sky) : null,
        flare: !work || plain
            ? null
            : low
            ? const AuroraFlare(width: .86, height: 46, strength: .8, fold: .3)
            : const AuroraFlare(width: .9, height: 104, fold: .34, curtain: 26),
      ),
      child: StintRoom(padding: padding, child: child),
    );
  }
}

/// The rows under it tell who is at work: each is a panel, and [who] has light in
/// theirs.
class _Runs extends InheritedWidget {
  const _Runs(this.who, {required super.child});

  final String who;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Runs>()?.who;

  @override
  bool updateShouldNotify(_Runs oldWidget) => who != oldWidget.who;
}

/// A title over a part of a page, and what stands at its end.
class _Heading extends StatelessWidget {
  const _Heading(this.title, {this.end});

  final String title;
  final Widget? end;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: Semantics(
          header: true,
          child: Text(title, style: context.kit.text(context).title),
        ),
      ),
      if (end case final end?)
        DefaultTextStyle.merge(
          style: context.kit.text(context).quiet,
          child: end,
        ),
    ],
  );
}

/// A row on the page. A panel comes under it with a pointer, and stays while it is
/// chosen; one that tells who is at work is a panel with the sky in it.
class _Line extends StatelessWidget {
  const _Line({
    super.key,
    this.leading,
    required this.title,
    this.titleLines = 2,
    this.facts,
    this.factLines,
    this.trailing,
    this.act,
    this.selected = false,
    this.onPressed,
    this.onHold,
  });

  final Widget? leading;
  final String title;
  final int titleLines;
  final String? facts;
  final int? factLines;
  final Widget? trailing;

  /// What stands on the row's end and is pressed by itself.
  final Widget? act;
  final bool selected;
  final VoidCallback? onPressed, onHold;

  @override
  Widget build(BuildContext context) {
    final words = Text(
      title,
      maxLines: titleLines,
      overflow: TextOverflow.ellipsis,
    );
    final who = _Runs.of(context), runs = who != null;
    final row = StintRow(
      // Its words begin where the page's do.
      reach: EdgeInsets.symmetric(horizontal: runs ? 0 : 10),
      control: act,
      // A row's dots end where the words over the list do.
      past: act is Row ? _Key.inset : 0,
      // What stands at its end is heard with it.
      row: MergeSemantics(
        child: AuroraListTile(
          // The row that is open is a panel; no light comes up in it.
          style: const AuroraStyle(
            minimumSize: WidgetStatePropertyAll(Size(0, 60)),
          ).merge(context.unlit),
          leading: leading,
          title: onHold == null
              ? words
              : Semantics(onLongPress: onHold, child: words),
          subtitle: facts == null
              ? null
              : Text(
                  facts!,
                  maxLines: factLines ?? 3,
                  overflow: TextOverflow.ellipsis,
                ),
          trailing: trailing == null && act == null
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    if (trailing case final trailing?) _Quiet(child: trailing),
                    if (act != null) const StintRowSpace(),
                  ],
                ),
          selected: selected,
          onTap: onPressed,
        ),
      ),
    );
    return runs
        ? _Panel(
            sky: [if (agentOf(who) != null) who],
            low: true,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _Quiet(child: row),
          )
        : row;
  }
}

/// The board in grey. The sky comes up only in a task somebody is at right now;
/// what is done has no panel any more.
class _Board extends StatelessWidget {
  const _Board({
    required this.label,
    required this.columns,
    required this.canMove,
    required this.onMove,
    required this.onOpen,
    required this.card,
  });

  final String label;
  final List<RawBoardColumn<Task>> columns;
  final bool Function(RawBoardMove<Task> move) canMove;
  final ValueChanged<RawBoardMove<Task>> onMove;
  final ValueChanged<Task> onOpen;
  final Widget Function(Task task) card;

  static const _side = 16.0, _foot = 24.0;

  @override
  Widget build(BuildContext context) {
    final theme = context.aurora, c = theme.colors;
    final text = context.kit.text(context), crew = context.crew;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth + 2 * _side;
        final least = leastStage(context) + 2 * _side;
        final fits = wide >= 4 * least;
        // Where the stages don't all fit, they go on to the window's edges.
        final over = fits ? _side : _Page.marginOf(context);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: -over,
              right: -over,
              top: 0,
              // On to the window's edge: no column ends over it.
              bottom: -_foot,
              child: RawBoard<Task>(
                padding: EdgeInsets.symmetric(horizontal: over - _side),
                semanticLabel: label,
                columns: columns,
                columnSpacing: 0,
                columnWidth: math.max(least, (wide / 4).floorToDouble()),
                itemSpacing: 12,
                keyOf: (task) => task.id,
                labelOf: (task) => context.words.text(task.title),
                canMove: canMove,
                onMove: onMove,
                onActivate: onOpen,
                itemsPadding: const EdgeInsets.fromLTRB(
                  _side,
                  14,
                  _side,
                  32 + _foot,
                ),
                slotBuilder: (_) => AuroraSurface(
                  effects: theme.effects,
                  face: AuroraFace(fill: c.well, radius: 16, reach: 0),
                  child: const SizedBox.expand(),
                ),
                columnBuilder: (context, column, cards) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: _side,
                        vertical: 4,
                      ),
                      child: Row(
                        spacing: 8,
                        children: [
                          Flexible(
                            child: Semantics(
                              header: true,
                              child: Text(
                                column.column.label,
                                style: text.name,
                              ),
                            ),
                          ),
                          Text(
                            context.words.number(column.count),
                            style: text.quiet,
                          ),
                        ],
                      ),
                    ),
                    Expanded(child: cards),
                  ],
                ),
                itemBuilder: (context, task, details) {
                  final stage = crew.stageOf(task);
                  final inside = Padding(
                    padding: const EdgeInsets.all(14),
                    child: SizedBox(
                      width: double.infinity,
                      child: _Quiet(child: card(task)),
                    ),
                  );
                  final touched =
                      details.isDragged ||
                      details.states.contains(WidgetState.hovered) ||
                      details.states.contains(WidgetState.focused);
                  if (stage == Stage.done && !touched) {
                    return Opacity(opacity: .72, child: inside);
                  }
                  return _Panel(
                    sky: _skyOver(context, (one) => one.id == task.id),
                    low: true,
                    floats: details.isDragged,
                    radius: 16,
                    padding: EdgeInsets.zero,
                    states: details.states,
                    child: inside,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// The hours of a few days, each a grey bar as high as its hours. While the timer
/// runs the sky comes up in today's.
class _Days extends StatelessWidget {
  const _Days({
    required this.label,
    required this.names,
    required this.minutes,
    required this.today,
    this.height = 132,
    this.figures = false,
  });

  final String label;
  final List<String> names;
  final List<int> minutes;
  final int today;
  final double height;

  /// Whether each day's hours are written over it.
  final bool figures;

  @override
  Widget build(BuildContext context) {
    final theme = context.aurora, c = theme.colors, w = context.words;
    final text = context.kit.text(context);
    final scale = weekScale(minutes);
    final runs = context.crew.c.data.timer != null;
    return Semantics(
      container: true,
      label: [
        label,
        for (final (i, name) in names.indexed)
          '$name ${w.duration(minutes[i])}',
      ].join(w.listSeparator),
      excludeSemantics: true,
      child: BarWords(
        words: w,
        names: names,
        minutes: minutes,
        style: text.small,
        figures: figures,
        builder: (hours) => SizedBox(
          height:
              height * MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, name) in names.indexed)
                Expanded(
                  child: Column(
                    spacing: 8,
                    children: [
                      if (figures)
                        Text(
                          hours[i],
                          maxLines: 1,
                          softWrap: false,
                          style: text.small,
                        ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, box) => Align(
                            alignment: Alignment.bottomCenter,
                            child: SizedBox(
                              width: 32,
                              height: math.max(
                                4,
                                box.maxHeight * minutes[i] / scale,
                              ),
                              child: AuroraSurface(
                                effects: theme.effects,
                                running: i == today && runs,
                                face: AuroraFace(
                                  fill: minutes[i] == 0
                                      ? c.track
                                      : i == today
                                      ? c.chosen
                                      : c.raised,
                                  radius: minutes[i] == 0 ? 2 : 9,
                                  reach: 0,
                                  flare:
                                      i == today &&
                                          runs &&
                                          theme.effects.light != 0
                                      ? const AuroraFlare(width: 1, height: 60)
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        name,
                        maxLines: 1,
                        softWrap: false,
                        style: i == today
                            ? text.small.copyWith(color: c.ink)
                            : text.small,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
