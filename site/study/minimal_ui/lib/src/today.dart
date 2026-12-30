part of '../stint_minimal.dart';

extension _Today on _WorkspaceState {
  /// The day on one sheet: the greeting, the running timer as a line of it, then
  /// what waits for Maya, and beside that her plan.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      topBar: _InBar(
        child: MinimalAppBar(
          title: w.today,
          // Beside a phone's buttons large words have room for the date alone.
          subtitle: [
            if (!phone || !largeText(context)) w.weekday(studyToday),
            w.shortDate(studyToday),
          ].join(w.dot),
          large: false,
          actions: [
            if (searchAct case final search?)
              KeyedSubtree(key: commandSpot, child: search),
            // A phone's bar has no place for New and for Settings.
            if (phone) ...[
              Builder(
                builder: (anchor) => _IconAct(
                  icon: LucideIcons.plus,
                  label: w.startNew,
                  act: () => startNew(anchor),
                ),
              ),
              _IconAct(
                icon: LucideIcons.settings2,
                label: w.settings,
                act: () => go(Place.settings),
              ),
            ],
          ],
        ),
      ),
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 840;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = phone
                ? NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const NeedsYou());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: MinimalSpacing.s24,
              children: children,
            );
            return column([
              Semantics(
                header: true,
                child: Text(w.greeting, style: context.minimalTheme.display),
              ),
              KeyedSubtree(key: timerSpot, child: const _TimerLine()),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 56,
                  children: [
                    Expanded(
                      flex: 8,
                      child: column([needs, const AtWorkNow()]),
                    ),
                    Expanded(flex: 5, child: plan),
                  ],
                )
              else ...[
                needs,
                plan,
                const AtWorkNow(),
              ],
            ]);
          },
        ),
      ),
    );
  }
}

/// The timer as one line of the page: what it runs on, how long, and the two
/// things to do with it. Stopped, the line stays, with the task it would start.
class _TimerLine extends StatelessWidget {
  const _TimerLine();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.minimalTheme, text = context.kit.text(context);
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => MinimalCommand.show(
      context,
      title: w.switchTask,
      hintText: w.search,
      emptyTitle: Text(w.noMatches),
      actions: [
        for (final task in choices)
          MinimalCommandItem(
            w.text(task.title),
            group: c.projectName(task.project),
            onSelected: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    final lamp = AnimatedContainer(
      duration: context.minimalStill ? Duration.zero : t.motion.base,
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? t.primary : t.background,
        border: Border.all(color: active ? t.primary : t.borderStrong),
      ),
    );
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: MinimalSpacing.s2,
      children: [
        Text(shown == null ? w.noTimerTasks : w.text(shown.title), style: t.h3),
        StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(minutes: 1)),
          initialData: c.repository.now(),
          builder: (context, time) => Facts([
            if (active) ...[
              c.projectName(task.project),
              if (c.estimateAt(time.data!) case final spent?)
                w.spentOfEstimate(spent.spent, spent.estimate)
              else
                w.since(running.start),
            ] else
              w.stoppedTimer,
          ]),
        ),
      ],
    );
    Widget reading(DateTime now) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: t.figure.copyWith(
              fontSize: 28,
              height: 1.15,
              letterSpacing: -1,
              fontWeight: FontWeight.w500,
              color: active ? t.foreground : text.faint,
            ),
          ),
        ),
      );
    }

    final clock = running == null
        ? reading(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => reading(now.data!),
          );
    Widget start({required bool wide}) => MinimalButton(
      variant: MinimalButtonVariant.secondary,
      icon: Icon(active ? LucideIcons.square : LucideIcons.play),
      expand: wide,
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    Widget turn({required bool wide}) => MinimalButton(
      variant: wide
          ? MinimalButtonVariant.secondary
          : MinimalButtonVariant.ghost,
      expand: wide,
      onPressed: choices.isEmpty ? null : pick,
      child: Text(w.switchTask),
    );

    final line = LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
        // Two keys, each as wide as one may be, fill a narrower line whole.
        if (width >= 640) {
          return Row(
            spacing: MinimalSpacing.s16,
            children: [
              lamp,
              Expanded(child: about),
              clock,
              Row(
                spacing: MinimalSpacing.s4,
                children: [start(wide: false), turn(wide: false)],
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: MinimalSpacing.s16,
          children: [
            Row(
              spacing: MinimalSpacing.s12,
              children: [
                lamp,
                Expanded(flex: 3, child: about),
                Expanded(flex: 2, child: clock),
              ],
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 2 * MinimalLayout.controlMax + 8,
                ),
                child: StintPair(
                  first: start(wide: true),
                  second: turn(wide: true),
                ),
              ),
            ),
          ],
        );
      },
    );
    if (_Group.raised(context)) {
      return MinimalCard(padding: MinimalInsets.all16, child: line);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Rule(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s16),
          child: line,
        ),
        const _Rule(),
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
    return _Titled(
      title: w.todaysPlan,
      count: tasks.isEmpty
          ? null
          : w.progress(tasks.where((t) => t.done).length, tasks.length),
      child: tasks.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: MinimalSpacing.s8),
              child: Text(w.noTasksToday, style: context.minimalTheme.body),
            )
          // Tab walks the whole list before what is under it.
          : StintGroup(
              child: StintGripList(
                builder: (row) => MinimalReorderableListView<Task>(
                  items: tasks,
                  labelOf: (task) => w.text(task.title),
                  onReorder: c.movePlan,
                  itemBuilder: (_, task) =>
                      row((beside) => _PlanRow(task, beside: beside)),
                ),
              ),
            ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task, {required this.beside});

  final Task task;

  /// The width the list keeps beside the row: the grip before it, and an inset
  /// after it.
  final double beside;

  @override
  Widget build(BuildContext context) {
    final t = context.minimalTheme, c = context.crew.c, w = c.words;
    const end = MinimalSpacing.s12;
    final grip = beside - end, running = c.data.timer?.taskId == task.id;
    return StintRow(
      reach: EdgeInsetsDirectional.only(start: grip, end: end),
      row: MinimalPressable(
        key: ValueKey('plan-${task.id}'),
        onPressed: () => c.changeTasks([task.id], done: !task.done),
        checked: task.done,
        semanticLabel: [
          w.text(task.title),
          c.projectName(task.project),
          if (running) w.runningTimer,
        ].join(w.listSeparator),
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(grip, 9, end, 9),
            child: Row(
              spacing: MinimalSpacing.s12,
              children: [
                MinimalCheckMark(value: task.done),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: MinimalSpacing.s2,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: context.minimalStill
                            ? Duration.zero
                            : t.motion.fast,
                        style: t.body.copyWith(
                          fontWeight: FontWeight.w500,
                          color: task.done ? t.mutedForeground : t.foreground,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                        child: Text(w.text(task.title)),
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
    );
  }
}
