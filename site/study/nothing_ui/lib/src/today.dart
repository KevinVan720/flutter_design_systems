part of '../stint_nothing.dart';

extension _Today on _WorkspaceState {
  /// What runs, in the first squares; what waits for Maya; her plan; and who is
  /// at work. A wide window has the day's figures in the same line.
  Widget today() => _Page(
    // Large words leave no room for the greeting beside the buttons.
    title: largeText(context) && context.isPhone ? w.today : w.greeting,
    facts: [w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot),
    acts: [
      if (searchAct case final search?)
        KeyedSubtree(key: commandSpot, child: search),
      if (!beside) ...[
        Builder(
          builder: (anchor) => _Tool(
            NothingIcons.add,
            label: w.startNew,
            onPressed: () => startNew(anchor),
          ),
        ),
        // The pill at the foot has no place for Settings.
        _Tool(
          NothingIcons.settings,
          label: w.settings,
          onPressed: () => go(Place.settings),
        ),
      ],
    ],
    body: WhenReady(
      this,
      builder: (context) => LayoutBuilder(
        builder: (context, box) {
          final large = largeText(context);
          final wide = box.maxWidth >= 640 && !large;
          const figures = [_DayFigure(), _WeekFigure()];
          final needs = NeedsYou(spot: needsSpot);
          final plan = KeyedSubtree(key: planSpot, child: const _Plan());
          Widget column(List<Widget> parts) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: parts,
          );
          // One key: the grid stands where it is as the window changes.
          Widget grid(int across, List<Widget> squares) =>
              _Grid(across: large ? 1 : across, children: squares);
          final first = KeyedSubtree(
            key: timerSpot,
            child: grid(wide ? 4 : 2, [
              const _Dial(),
              const _TimerTask(),
              if (wide) ...figures,
            ]),
          );
          return wide
              ? column([
                  first,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(child: PagePart(child: needs)),
                      Expanded(
                        child: PagePart(child: column([plan, const _AtWork()])),
                      ),
                    ],
                  ),
                ])
              : column([
                  if (large && context.isPhone)
                    Text(w.greeting, style: context.look.textTheme.headline),
                  first,
                  needs,
                  plan,
                  grid(2, figures),
                  const _AtWork(),
                ]);
        },
      ),
    ),
  );
}

/// The timer's dial: a clock of its own, whose dot goes round once an hour.
class _Dial extends StatelessWidget {
  const _Dial();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, timer = c.data.timer;
    final active = timer != null && context.host.timer.task != null;
    final round = BorderRadius.circular(
      math.min(999, context.look.corners.control),
    );
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: AspectRatio(
          aspectRatio: 1,
          child: NothingCard(
            style: NothingStyle(
              padding: const WidgetStatePropertyAll(EdgeInsets.all(9)),
              borderRadius: WidgetStatePropertyAll(round),
            ),
            child: LayoutBuilder(
              builder: (context, box) => _Ticks(
                builder: (now) {
                  final past = active
                      ? now.difference(timer.start)
                      : Duration.zero;
                  final value = w.elapsed(past);
                  // A dial says how far round it is; here that is the time in its
                  // middle.
                  return Semantics(
                    identifier: 'stint-elapsed',
                    label: w.elapsedLabel(value),
                    excludeSemantics: true,
                    child: NothingGauge.dial(
                      value: past.inSeconds / 60 % 60,
                      max: 60,
                      size: box.maxWidth,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          // Its digits read left to right in every language.
                          textDirection: TextDirection.ltr,
                          textScaler: TextScaler.noScaling,
                          maxLines: 1,
                          style:
                              NothingTextTheme.sized(
                                context.look.textTheme.clock,
                                box.maxWidth * .13,
                              ).copyWith(
                                color: active ? null : context.colors.inkFaint,
                              ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What the timer runs on and how that stands against the estimate. Stopped, it
/// offers the task it would start.
class _TimerTask extends StatelessWidget {
  const _TimerTask();

  @override
  Widget build(BuildContext context) {
    final host = context.host, text = context.kit.text(context);
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showNothingCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          NothingCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    return _Square(
      tight: context.isPhone,
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Over(active ? w.runningTimer : w.stoppedTimer),
          const SizedBox(height: 6),
          Text(
            shown == null ? w.noTimerTasks : w.text(shown.title),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: text.name,
          ),
          const SizedBox(height: 2),
          if (active)
            StreamBuilder<DateTime>(
              stream: c.ticks(const Duration(minutes: 1)),
              initialData: c.repository.now(),
              builder: (context, now) => switch (c.estimateAt(now.data!)) {
                (:final spent, :final estimate)? => Text(
                  w.spentOfEstimate(spent, estimate),
                  style: text.quiet.copyWith(
                    color: spent > estimate ? text.bad : null,
                  ),
                ),
                null => const SizedBox.shrink(),
              },
            )
          else if (shown != null)
            Text(c.projectName(shown.project), style: text.quiet),
        ],
      ),
      foot: _TimerKeys(
        active: active,
        onTurn: active
            ? c.stopTimer
            : next == null
            ? null
            : () => c.track(next.id),
        onSwitch: choices.isEmpty ? null : pick,
      ),
    );
  }
}

/// The two keys of the timer: in words where both have room, else their signs.
class _TimerKeys extends StatelessWidget {
  const _TimerKeys({
    required this.active,
    required this.onTurn,
    required this.onSwitch,
  });

  final bool active;
  final VoidCallback? onTurn, onSwitch;

  @override
  Widget build(BuildContext context) {
    final w = context.words, style = context.look.textTheme.label;
    final turn = active ? w.stopTimer : w.startTimer;
    final sign = NothingIcon(active ? NothingIcons.stop : NothingIcons.play);
    return LayoutBuilder(
      builder: (context, box) {
        final words =
            textWidth(context, turn, style) +
            textWidth(context, w.switchTask, style);
        // What the two take beside their words: room, the sign, the gap.
        if (words + 110 <= box.maxWidth) {
          const slim = NothingStyle(
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 14),
            ),
          );
          return Row(
            spacing: 8,
            children: [
              NothingButton.primary(
                icon: sign,
                style: slim,
                onPressed: onTurn,
                child: Text(turn),
              ),
              NothingButton(
                style: slim,
                onPressed: onSwitch,
                child: Text(w.switchTask),
              ),
            ],
          );
        }
        return Row(
          spacing: 8,
          children: [
            NothingTooltip(
              message: turn,
              child: NothingIconButton.primary(
                icon: sign,
                semanticLabel: turn,
                onPressed: onTurn,
              ),
            ),
            _Tool(NothingIcons.swap, label: w.switchTask, onPressed: onSwitch),
          ],
        );
      },
    );
  }
}

/// Today's hours in dots, on their way to a day's share of the week's target.
class _DayFigure extends StatelessWidget {
  const _DayFigure();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, host = context.host;
    final today = c.dailyMinutes(mondayOf(studyToday))[studyToday.weekday - 1];
    final target = c.settings.weekTarget ~/ 5;
    return _Square(
      onPressed: () => host.showThisWeek(),
      label: [w.ofTarget(today, target), w.today].join(w.listSeparator),
      head: _Over(w.today),
      foot: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          LayoutBuilder(
            builder: (context, box) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '${w.number(today ~/ 60)}:'
                '${w.number(today % 60).padLeft(2, w.number(0))}',
                textDirection: TextDirection.ltr,
                textScaler: TextScaler.noScaling,
                // As large as its square.
                style: NothingTextTheme.sized(
                  context.look.textTheme.figure,
                  (box.maxWidth * .42).clamp(48, 110),
                ),
              ),
            ),
          ),
          _DotLine(target == 0 ? 1 : today / target),
          Text(
            w.ofTarget(today, target),
            style: context.kit.text(context).quiet,
          ),
        ],
      ),
    );
  }
}

/// The week's hours, a dot for each.
class _WeekFigure extends StatelessWidget {
  const _WeekFigure();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, host = context.host;
    final week = mondayOf(studyToday), total = c.totalMinutes(week);
    return _Square(
      onPressed: () => host.showThisWeek(),
      label: [w.duration(total), w.hoursThisWeek].join(w.listSeparator),
      head: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          _Over(w.thisWeek),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              w.duration(total),
              style: NothingTextTheme.sized(context.look.textTheme.display, 26),
            ),
          ),
        ],
      ),
      foot: _DayDots(
        names: [for (var i = 0; i < 7; i++) w.weekdayNarrow(addDays(week, i))],
        said: [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))],
        minutes: c.dailyMinutes(week),
        today: studyToday.weekday - 1,
      ),
    );
  }
}

/// Everybody at work, a square each: an agent's glyph plays on it, and how long
/// it has been at it stands in dots.
class _AtWork extends StatelessWidget {
  const _AtWork();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    final type = context.look.textTheme;
    final all = [
      for (final now in crew.atWork)
        if (c.data.tasks.where((t) => t.id == now.task).firstOrNull
            case final task?)
          (now, task),
    ];
    String since(DateTime from) =>
        w.duration(math.max(1, crew.now.difference(from).inMinutes));
    return _Section(
      title: w.atWorkNow,
      child: LayoutBuilder(
        builder: (context, box) => _Grid(
          across: largeText(context) ? 1 : (box.maxWidth ~/ 168).clamp(2, 4),
          children: [
            for (final (now, task) in all)
              SaysHowFar(
                task.id,
                builder: (context) => _Tile(
                  picture: kit.face(context, now.who, size: 44),
                  corner: ValueListenableBuilder(
                    valueListenable: crew.seconds,
                    builder: (context, _, _) => Text(
                      since(now.since).onOneLine,
                      style: NothingTextTheme.sized(type.figure, 20),
                    ),
                  ),
                  title: w.text(task.title),
                  facts: [
                    crew.shortName(now.who),
                    if (now.of case final of?)
                      w.countOf(now.done!, of)
                    else
                      c.projectName(task.project),
                  ].join(w.dot),
                  label: [
                    c.personName(now.who),
                    w.text(task.title),
                    since(now.since),
                  ].join(w.listSeparator),
                  onPressed: () => context.host.open(task),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The day's plan in Maya's order: a press checks a task off, its grip moves it,
/// or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return _Section(
      title: w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      child: tasks.isEmpty
          ? NothingCard(
              child: Text(
                w.noTasksToday,
                style: context.kit.text(context).quiet,
              ),
            )
          : NothingCard(
              // Its lines run from edge to edge, its rows keep the card's room.
              style: const NothingStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(vertical: 2),
                ),
              ),
              // Tab walks the whole list before what is under it.
              child: StintGroup(
                child: NothingReorderableList<Task>(
                  items: tasks,
                  style: const NothingStyle(
                    padding: WidgetStatePropertyAll(
                      EdgeInsetsDirectional.fromSTEB(16, 6, 3, 6),
                    ),
                  ),
                  keyOf: (task) => task.id,
                  labelOf: (task) => w.text(task.title),
                  onReorder: c.movePlan,
                  itemBuilder: (_, task) => _PlanRow(task),
                ),
              ),
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context);
    final running = c.data.timer?.taskId == task.id;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: RawButton(
        key: ValueKey('plan-${task.id}'),
        role: RawButtonRole.checkbox,
        checked: task.done,
        onPressed: () => c.changeTasks([task.id], done: !task.done),
        builder: (context, states, _) => NothingSurface(
          face: NothingFace(
            fill: context.colors.ink.withValues(alpha: 0),
            radius: 12,
            focus: states.contains(WidgetState.focused) ? 1 : 0,
          ),
          // The tick is a picture: the row is what is pressed.
          child: Row(
            spacing: 24,
            children: [
              // Its own room for a finger is the row's here.
              SizedBox.square(
                dimension: 24,
                child: OverflowBox(
                  maxWidth: 56,
                  maxHeight: 56,
                  child: ExcludeFocus(
                    child: IgnorePointer(
                      child: ExcludeSemantics(
                        child: NothingCheckbox(
                          value: task.done,
                          onChanged: (_) {},
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.text(task.title),
                      style: text.row.copyWith(
                        color: task.done ? text.faint : null,
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Facts([
                      c.projectName(task.project),
                      if (running) w.runningTimer,
                    ]),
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
