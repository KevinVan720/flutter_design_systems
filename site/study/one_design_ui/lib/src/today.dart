part of '../stint_one_design.dart';

extension _Today on _WorkspaceState {
  /// What runs, large in the part one looks at; under it all there is to press:
  /// the timer's two buttons, what waits for Maya, her plan. In a wide window
  /// the timer and the week stay at the start and the rest scrolls beside them.
  Widget today() {
    final acts = [
      if (searchAct case final search?)
        KeyedSubtree(key: commandSpot, child: search),
      if (!beside) ...[
        if (!phone)
          Builder(
            builder: (anchor) => _Tool(
              OneIcons.add,
              label: w.startNew,
              onPressed: () => startNew(anchor),
            ),
          ),
        // The bar has no place for Settings.
        _Tool(
          OneIcons.settingsOutline,
          label: w.settings,
          onPressed: () => go(Place.settings),
        ),
      ],
    ];
    Widget column(List<Widget> parts) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 18,
      children: parts,
    );
    final needs = NeedsYou(spot: needsSpot);
    final plan = KeyedSubtree(key: planSpot, child: const _Plan());
    if (wide && !largeText(context)) {
      return _Page(
        title: w.greeting,
        facts: _day,
        acts: acts,
        glow: const OneGlow(),
        scroll: c.state != DataState.ready,
        body: WhenReady(
          this,
          builder: (_) => _LookAndTouch(
            look: column([
              KeyedSubtree(
                key: timerSpot,
                child: const Padding(
                  padding: EdgeInsets.only(top: 34, bottom: 16),
                  child: _Now(large: true),
                ),
              ),
              const _TimerKeys(),
              const _Hours(),
              const _AtWork(),
            ]),
            touch: column([needs, plan]),
          ),
        ),
      );
    }
    final tall = _Page.isTall(context) && c.state == DataState.ready;
    return _Page(
      title: tall ? w.today : w.greeting,
      glow: const OneGlow(),
      acts: acts,
      answer: tall
          ? Column(
              spacing: 2,
              children: [
                Text(w.greeting, style: context.look.textTheme.title),
                const _Elapsed(),
              ],
            )
          : null,
      under: tall ? const _TimerTask() : null,
      body: WhenReady(
        this,
        builder: (context) => column([
          if (!tall)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: _Now(),
            ),
          KeyedSubtree(key: timerSpot, child: const _TimerKeys()),
          needs,
          plan,
          const _Hours(),
          const _AtWork(),
        ]),
      ),
    );
  }

  String get _day =>
      [w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot);
}

/// Builds with the studio's clock, each second while Maya's timer runs.
class _Ticks extends StatelessWidget {
  const _Ticks({required this.builder});

  final Widget Function(DateTime now) builder;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c;
    if (c.data.timer == null) return builder(c.repository.now());
    return StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(seconds: 1)),
      initialData: c.repository.now(),
      builder: (_, now) => builder(now.data!),
    );
  }
}

/// What runs, for a page without the empty part over it.
class _Now extends StatelessWidget {
  const _Now({this.large = false});

  final bool large;

  @override
  Widget build(BuildContext context) => DefaultTextStyle.merge(
    textAlign: TextAlign.center,
    child: Column(
      spacing: 6,
      children: [
        _Elapsed(size: large ? 76 : 60),
        const _TimerTask(),
      ],
    ),
  );
}

/// How long the timer has run, in figures as large as Samsung's Clock has them.
class _Elapsed extends StatelessWidget {
  const _Elapsed({this.size = 60});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, timer = c.data.timer;
    final active = timer != null && context.host.timer.task != null;
    return _Ticks(
      builder: (now) {
        final value = w.elapsed(
          active ? now.difference(timer.start) : Duration.zero,
        );
        return Semantics(
          container: true,
          identifier: 'stint-elapsed',
          label: w.elapsedLabel(value),
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              // Its digits read left to right in every language.
              textDirection: TextDirection.ltr,
              maxLines: 1,
              style: context.look.textTheme.display.copyWith(
                fontSize: size,
                height: 1.16,
                fontWeight: FontWeight.w400,
                fontVariations: const [FontVariation.weight(400)],
                color: active ? null : context.colors.inkMuted,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// What the timer runs on and how that stands against the estimate; stopped,
/// the task it would start.
class _TimerTask extends StatelessWidget {
  const _TimerTask();

  @override
  Widget build(BuildContext context) {
    final type = context.look.textTheme, c = context.crew.c, w = c.words;
    final (:task, choices: _, :next) = context.host.timer;
    final active = c.data.timer != null && task != null;
    final shown = active ? task : next;
    final quiet = type.secondary.copyWith(color: context.colors.inkSoft);
    return Column(
      spacing: 3,
      children: [
        Text(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: type.label,
        ),
        if (active)
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) => switch (c.estimateAt(now.data!)) {
              (:final spent, :final estimate)? => Text(
                w.spentOfEstimate(spent, estimate),
                style: quiet.copyWith(
                  color: spent > estimate ? context.colors.danger : null,
                ),
              ),
              null => const SizedBox.shrink(),
            },
          )
        else if (shown != null)
          Text(c.projectName(shown.project), style: quiet),
      ],
    );
  }
}

/// The timer's two buttons, each half of the line, as under a stopwatch.
class _TimerKeys extends StatelessWidget {
  const _TimerKeys();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final (:task, :choices, :next) = host.timer;
    final active = c.data.timer != null && task != null;

    void pick() => showOneCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          OneCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            icon: _ProjectTile(task.project, size: 24),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    return StintPair(
      spacing: 9,
      runSpacing: 9,
      first: OneButton(
        onPressed: choices.isEmpty ? null : pick,
        child: Text(w.switchTask),
      ),
      second: OneButton.primary(
        onPressed: active
            ? c.stopTimer
            : next == null
            ? null
            : () => c.track(next.id),
        child: Text(active ? w.stopTimer : w.startTimer),
      ),
    );
  }
}

/// The day's hours and the week's, a bar for each day.
class _Hours extends StatelessWidget {
  const _Hours();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, host = context.host;
    final type = context.look.textTheme, text = context.kit.text(context);
    final week = mondayOf(studyToday), total = c.totalMinutes(week);
    final target = c.settings.weekTarget;
    return OneCard(
      onTap: () => host.showThisWeek(),
      semanticLabel: [
        w.ofTarget(total, target),
        w.hoursThisWeek,
      ].join(w.listSeparator),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(w.hoursThisWeek, style: text.heading),
            const SizedBox(height: 4),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(w.duration(total), style: type.headline),
                Text(w.toTarget(total, target), style: text.quiet),
              ],
            ),
            const SizedBox(height: 18),
            _Days(
              names: [
                for (var i = 0; i < 7; i++) w.weekdayNarrow(addDays(week, i)),
              ],
              said: [for (var i = 0; i < 7; i++) w.weekday(addDays(week, i))],
              minutes: c.dailyMinutes(week),
              today: studyToday.weekday - 1,
            ),
          ],
        ),
      ),
    );
  }
}

/// A few days as bars with round ends, each in a pale one of a day's full
/// height, as Samsung's Health has them.
class _Days extends StatelessWidget {
  const _Days({
    this.label,
    required this.names,
    required this.said,
    required this.minutes,
    required this.today,
    this.height = 96,
  });

  /// What a screen reader calls them all.
  final String? label;

  /// The days, as they are written and as they are read out.
  final List<String> names, said;
  final List<int> minutes;
  final int today;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors, type = context.look.textTheme, w = context.words;
    final most = minutes.fold(300, math.max);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: Row(
        children: [
          for (final (i, minutes) in minutes.indexed)
            Expanded(
              child: Semantics(
                container: true,
                label: said[i],
                value: w.duration(minutes),
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    SizedBox(
                      width: 14,
                      height: height,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: c.track,
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: SizedBox(
                            width: 14,
                            height: minutes == 0
                                ? 0
                                : math.max(14, height * minutes / most),
                            child: DecoratedBox(
                              decoration: ShapeDecoration(
                                shape: const StadiumBorder(),
                                color: i == today
                                    ? c.accent
                                    : c.accent.withValues(alpha: .42),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Text(
                      names[i],
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.visible,
                      style: type.caption.copyWith(
                        color: i == today ? c.ink : c.inkMuted,
                        fontWeight: i == today ? FontWeight.w700 : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Everybody at work, people and agents in one group.
class _AtWork extends StatelessWidget {
  const _AtWork();

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words, kit = context.kit;
    return kit.list(
      context,
      title: w.atWorkNow,
      rows: [
        for (final now in crew.atWork)
          if (c.data.tasks.where((t) => t.id == now.task).firstOrNull
              case final task?)
            SaysHowFar(
              task.id,
              builder: (context) => kit.row(
                context,
                leading: kit.face(context, now.who),
                title: w.text(task.title),
                facts: [
                  crew.shortName(now.who),
                  c.projectName(task.project),
                  if (now.of case final of?) w.countOf(now.done!, of),
                ].join(w.dot),
                trailing: ValueListenableBuilder(
                  valueListenable: crew.seconds,
                  builder: (context, _, _) => Text(
                    w.duration(
                      math.max(1, crew.now.difference(now.since).inMinutes),
                    ),
                    style: kit.text(context).small,
                  ),
                ),
                onPressed: () => context.host.open(task),
              ),
            ),
      ],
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
          ? OneCard(
              child: Text(
                w.noTasksToday,
                style: context.kit.text(context).quiet,
              ),
            )
          : OneCard(
              style: const OneStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.fromSTEB(18, 4, 2, 4),
                ),
              ),
              // Tab walks the whole list before what is under it.
              child: FocusTraversalGroup(
                child: StintGripList(
                  builder: (row) => OneReorderableList<Task>(
                    items: tasks,
                    // The card has the room at the sides: the marks begin where
                    // those of a question do, and the grips end where its sign does.
                    style: const OneStyle(
                      padding: WidgetStatePropertyAll(
                        EdgeInsets.symmetric(vertical: 6),
                      ),
                    ),
                    keyOf: (task) => task.id,
                    labelOf: (task) => w.text(task.title),
                    onReorder: c.movePlan,
                    itemBuilder: (_, task) =>
                        row((beside) => _PlanRow(task, beside: beside)),
                  ),
                ),
              ),
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task, {required this.beside});

  final Task task;

  /// What the list keeps beside the row: its grip and its own padding.
  final double beside;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context);
    final running = c.data.timer?.taskId == task.id;
    final reach = EdgeInsetsDirectional.fromSTEB(14, 7, beside - 2, 7);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      // It lights from edge to edge, under its grip too.
      child: StintRow(
        reach: reach,
        row: RawButton(
          key: ValueKey('plan-${task.id}'),
          role: RawButtonRole.checkbox,
          checked: task.done,
          onPressed: () => c.changeTasks([task.id], done: !task.done),
          builder: (context, states, _) => OneSurface(
            states: states,
            face: OneFace(
              fill: context.colors.ink.withValues(alpha: 0),
              radius: 12,
              line: states.contains(WidgetState.focused) ? 1 : 0,
            ),
            // The tick is a picture: the row is what is pressed.
            child: Padding(
              padding: reach,
              child: Row(
                spacing: 28,
                children: [
                  // Its own room for a finger is the row's here.
                  SizedBox.square(
                    dimension: 20,
                    child: OverflowBox(
                      maxWidth: 56,
                      maxHeight: 56,
                      child: ExcludeFocus(
                        child: IgnorePointer(
                          child: ExcludeSemantics(
                            child: OneCheckbox(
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
        ),
      ),
    );
  }
}
