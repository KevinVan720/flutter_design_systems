part of '../stint_neumorphism.dart';

extension _Today on _WorkspaceState {
  /// The sheet this morning: the hollows that wait for Maya, and beside them her
  /// timer, the one thing on the page that stands furthest out.
  Widget today() => _Page(
    bar: _Bar(
      title: w.today,
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: commandSpot, child: search),
        // A phone's bar has no place for Settings.
        if (context.isPhone)
          kit.signButton(
            context,
            StudioSign.settings,
            w.settings,
            () => go(Place.settings),
          ),
      ],
    ),
    body: WhenReady(
      this,
      builder: (context) => LayoutBuilder(
        builder: (context, box) {
          final wide =
              box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 780;
          // Together the questions are higher than the window: the tour points
          // at the first.
          final needs = NeedsYou(spot: needsSpot);
          final timer = KeyedSubtree(
            key: timerSpot,
            child: _Timer(large: wide),
          );
          final plan = KeyedSubtree(key: planSpot, child: const _Plan());
          Widget column(List<Widget> children) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 36,
            children: children,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 28,
            children: [
              const _Greeting(),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 48,
                  children: [
                    Expanded(
                      flex: 7,
                      child: PagePart(
                        child: column([needs, const AtWorkNow()]),
                      ),
                    ),
                    Expanded(
                      flex: 5,
                      child: PagePart(child: column([timer, plan])),
                    ),
                  ],
                )
              else
                column([timer, needs, plan, const AtWorkNow()]),
            ],
          );
        },
      ),
    ),
  );
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Facts([w.weekday(studyToday), w.shortDate(studyToday)]),
        Semantics(
          header: true,
          child: Text(
            w.greeting,
            style: context.plaster.textTheme.page.copyWith(
              fontSize: context.isPhone ? 28 : 36,
              height: 1.2,
              fontWeight: FontWeight.w300,
            ),
          ),
        ),
      ],
    );
  }
}

/// Maya's timer, a dial: its groove fills as the time on the task goes, and a
/// mark stands at the task's estimate once it is past. Stopped, it sinks back almost
/// level with the sheet.
class _Timer extends StatelessWidget {
  const _Timer({required this.large});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final host = context.host, kit = context.kit, text = kit.text(context);
    final theme = context.plaster;
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showNeumorphicCommand(
      context,
      hint: w.search,
      commands: [
        for (final task in choices)
          RawCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    Widget dial(DateTime now) {
      final past = running == null
          ? Duration.zero
          : now.difference(running.start);
      final estimate = shown?.estimate ?? 0, spent = past.inSeconds / 60;
      final over = estimate > 0 && spent > estimate;
      // The scale ends at a round time.
      final end = <int>[30, 60, 120, 240, 480, 960].firstWhere(
        (minutes) => minutes >= math.max(spent, estimate),
        orElse: () => 1440,
      );
      final elapsed = w.elapsed(past);
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(elapsed),
        excludeSemantics: true,
        child: _Dial(
          size: large ? 288 : 148,
          value: spent,
          max: end.toDouble(),
          now: over ? estimate.toDouble() : null,
          figure: elapsed,
          live: active,
          clock: true,
        ),
      );
    }

    final clock = running == null
        ? dial(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => dial(now.data!),
          );
    final middle = large ? TextAlign.center : TextAlign.start;
    final words = shown == null
        ? Text(w.noTimerTasks, textAlign: middle, style: text.quiet)
        : Column(
            crossAxisAlignment: large
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                active ? w.runningTimer : w.stoppedTimer,
                style: text.quiet.copyWith(
                  color: active ? theme.colors.accentText : null,
                ),
              ),
              Text(w.text(shown.title), textAlign: middle, style: text.title),
              StreamBuilder<DateTime>(
                stream: c.ticks(const Duration(minutes: 1)),
                initialData: c.repository.now(),
                builder: (context, now) => Text(
                  [
                    c.projectName(shown.project),
                    if (active)
                      if (c.estimateAt(now.data!) case final spent?)
                        w.spentOfEstimate(spent.spent, spent.estimate)
                      else
                        w.since(running.start),
                  ].join(w.dot),
                  textAlign: middle,
                  style: text.quiet,
                ),
              ),
            ],
          );
    Widget turn({bool wide = false}) => active
        ? kit.button(
            context,
            w.stopTimer,
            c.stopTimer,
            sign: const _StopSign(),
            wide: wide,
          )
        : kit.button(
            context,
            w.startTimer,
            next == null ? null : () => c.track(next.id),
            act: StudioAct.main,
            sign: const Icon(LucideIcons.play),
            wide: wide,
          );
    Widget other({bool wide = false}) => kit.button(
      context,
      w.switchTask,
      choices.isEmpty ? null : pick,
      wide: wide,
    );
    final acts = StintPair(
      spacing: 14,
      first: turn(wide: true),
      second: other(wide: true),
      measureFirst: turn(),
      measureSecond: other(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 20,
      children: [
        if (large) ...[
          Center(child: clock),
          words,
        ] else if (largeText(context)) ...[
          Center(child: clock),
          words,
        ] else
          Row(
            spacing: 20,
            children: [
              clock,
              Expanded(child: words),
            ],
          ),
        acts,
      ],
    );
  }
}

/// The day's plan in Maya's order. A press pushes a task's button in, which is
/// done then, or brings it out again; its grip moves it, or a long press anywhere on it, or Alt and an
/// arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final colors = context.plaster.colors;
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Heading(
          w.todaysPlan,
          end: tasks.isEmpty
              ? null
              : Text(
                  w.progress(tasks.where((t) => t.done).length, tasks.length),
                ),
        ),
        const SizedBox(height: 4),
        const _Rule(),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(w.noTasksToday, style: context.kit.text(context).quiet),
          )
        else
          // Tab walks the whole list before what is under it.
          FocusTraversalGroup(
            child: RawReorderableList<Task>(
              items: tasks,
              keyOf: (task) => task.id,
              labelOf: (task) => w.text(task.title),
              onReorder: c.movePlan,
              shrinkWrap: true,
              proxyDecorator: (child, _, _) =>
                  _Shaped(_Relief.out, high: true, child: child),
              itemBuilder: (context, task, place) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StintRow(
                    row: _PlanLine(task),
                    control: place.buildHandle(
                      (context, states, _) => MouseRegion(
                        cursor: SystemMouseCursors.grab,
                        child: SizedBox.square(
                          dimension: 40,
                          child: Icon(
                            LucideIcons.gripVertical,
                            size: 18,
                            color: states.contains(WidgetState.focused)
                                ? colors.accentText
                                : colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (place.index < place.count - 1) const _Rule(),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PlanLine extends StatelessWidget {
  const _PlanLine(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    final colors = context.plaster.colors, text = context.kit.text(context);
    final c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    return NeumorphicTap(
      key: ValueKey('plan-${task.id}'),
      onPressed: () => c.changeTasks([task.id], done: !task.done),
      checked: task.done,
      button: false,
      surfaceOutset: const EdgeInsets.symmetric(horizontal: 12),
      semanticLabel: [
        w.text(task.title),
        c.projectName(task.project),
        if (running) w.runningTimer,
      ].join(w.listSeparator),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            spacing: 14,
            children: [
              ExcludeSemantics(
                child: IgnorePointer(
                  child: ExcludeFocus(
                    child: NeumorphicCheckbox.round(
                      value: task.done,
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      w.text(task.title),
                      style: text.row.copyWith(
                        color: task.done ? colors.textSecondary : null,
                        decoration: task.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    Text(
                      [
                        c.projectName(task.project),
                        if (running) w.runningTimer,
                      ].join(w.dot),
                      style: running && !task.done
                          ? text.quiet.copyWith(color: colors.accentText)
                          : text.quiet,
                    ),
                  ],
                ),
              ),
              const StintRowSpace(),
            ],
          ),
        ),
      ),
    );
  }
}

/// A dial: how far [value] is of [max], round a knob with the [figure] on it.
class _Dial extends StatelessWidget {
  const _Dial({
    required this.size,
    required this.value,
    required this.max,
    this.now,
    required this.figure,
    this.live = true,
    this.clock = false,
  });

  /// Whether its figure runs, and must keep its width.
  final bool clock;
  final double size, value, max;

  bool get large => size > 200;

  /// Where a mark stands on it.
  final double? now;
  final String figure;
  final bool live;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    // Large words stand under it.
    dimension: largeText(context) ? null : size,
    child: NeumorphicMiniDial(
      size: size,
      value: value,
      max: max,
      now: now,
      live: live,
      figure: figure,
      style: NeumorphicStyle(
        slots: {
          if (!live)
            NeumorphicReliefStyle.slot: const WidgetStatePropertyAll(
              NeumorphicReliefStyle(intensity: .3),
            ),
        },
        textStyle: WidgetStatePropertyAll(
          TextStyle(
            fontSize: large
                ? 38
                : clock
                ? 18
                : 20,
            height: 1.2,
            fontWeight: large ? FontWeight.w300 : FontWeight.w600,
            fontFeatures: [
              clock
                  ? const FontFeature.tabularFigures()
                  : const FontFeature.proportionalFigures(),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Stop, as on every player: a square, filled.
class _StopSign extends StatelessWidget {
  const _StopSign();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 13,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: IconTheme.of(context).color,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}
