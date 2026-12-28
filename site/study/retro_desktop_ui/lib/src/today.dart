part of '../stint_retro_desktop.dart';

extension _Today on _WorkspaceState {
  /// The day in one window: the alerts that wait, and beside them the clock, the
  /// plan and who is at what. In the hand the clock comes first.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.today,
      facts: [
        w.greeting,
        [w.weekday(studyToday), w.shortDate(studyToday)].join(' '),
      ],
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: commandSpot, child: search),
        // A phone's strip has no place for New and for Settings.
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
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 840;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = _Ground(
              _GroundOf.none,
              child: phone
                  ? NeedsYou(spot: needsSpot)
                  : KeyedSubtree(key: needsSpot, child: const NeedsYou()),
            );
            final clock = KeyedSubtree(key: timerSpot, child: const _Clock());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            const working = _Ground(_GroundOf.box, child: AtWorkNow());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: children,
            );
            final hello = Text(
              w.greeting,
              style: context.kit.text(context).quiet,
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 20,
                    children: [
                      Expanded(flex: 7, child: PagePart(child: needs)),
                      Expanded(
                        flex: 5,
                        child: PagePart(child: column([clock, plan, working])),
                      ),
                    ],
                  )
                : column([if (phone) hello, clock, needs, plan, working]);
          },
        ),
      ),
    );
  }
}

/// The desk's clock: how long Maya is at it, in the machine's own figures, what
/// it is, and the keys that stop and turn it. Stopped, it shows the task it
/// would start.
class _Clock extends StatelessWidget {
  const _Clock();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.desk, col = t.colors;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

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
          child: _Digits(
            value,
            style: t.textTheme.pixel(
              76,
              76,
              color: active ? col.text : col.textTertiary,
            ),
          ),
        ),
      );
    }

    Widget stop({required bool wide}) => RetroDesktopButton(
      Text(active ? w.stopTimer : w.startTimer),
      icon: active ? const _StopSign() : const Icon(LucideIcons.play),
      isDefaultAction: true,
      wide: wide,
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
    );
    Widget turn({required bool wide}) => RetroDesktopButton(
      Text(w.switchTask),
      wide: wide,
      onPressed: choices.isEmpty
          ? null
          : () => _find(
              context,
              label: w.switchTask,
              commands: [
                for (final task in choices)
                  RawCommand(
                    label: w.text(task.title),
                    group: c.projectName(task.project),
                    onPressed: () =>
                        active ? c.track(task.id) : host.queue(task.id),
                  ),
              ],
            ),
    );

    return RetroDesktopSurface(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          RetroDesktopWell(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Center(
              child: running == null
                  ? reading(c.repository.now())
                  : StreamBuilder<DateTime>(
                      stream: c.ticks(const Duration(seconds: 1)),
                      initialData: c.repository.now(),
                      builder: (_, now) => reading(now.data!),
                    ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shown == null ? w.noTimerTasks : w.text(shown.title),
                style: t.textTheme.sub,
              ),
              StreamBuilder<DateTime>(
                stream: c.ticks(const Duration(minutes: 1)),
                initialData: c.repository.now(),
                builder: (context, time) => Text(
                  [
                    if (active) ...[
                      c.projectName(task.project),
                      if (c.estimateAt(time.data!) case final spent?)
                        w.spentOfEstimate(spent.spent, spent.estimate)
                      else
                        w.since(running.start),
                    ] else
                      w.stoppedTimer,
                  ].join(w.dot),
                  style: t.textTheme.meta,
                ),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, box) => box.maxWidth >= 560
                ? Row(
                    spacing: 10,
                    children: [stop(wide: false), turn(wide: false)],
                  )
                : StintPair(first: stop(wide: true), second: turn(wide: true)),
          ),
        ],
      ),
    );
  }
}

/// Stop, as solid as the sign on a recorder.
class _StopSign extends StatelessWidget {
  const _StopSign();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 11,
    child: ColoredBox(color: IconTheme.of(context).color!),
  );
}

/// The day's plan in Maya's order: a press checks a task off, its grip moves it,
/// or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return _Ground(
      _GroundOf.none,
      child: _Section(
        w.todaysPlan,
        end: tasks.isEmpty
            ? null
            : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
        // The list brings its own box.
        child: tasks.isEmpty
            ? RetroDesktopWell(
                padding: const EdgeInsets.all(12),
                child: Text(w.noTasksToday, style: context.desk.textTheme.body),
              )
            : // Tab walks the whole list before what is under it.
              FocusTraversalGroup(
                child: StintGripList(
                  builder: (row) => RetroDesktopReorderableListView<Task>(
                    items: tasks,
                    labelOf: (task) => w.text(task.title),
                    gripLabel: w.dragToMove,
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

  /// The width the list keeps beside the row for its grip.
  final double beside;

  @override
  Widget build(BuildContext context) {
    final t = context.desk, c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    // The list's own room: 12 before the row, and its grip after it. The press
    // is as wide as both.
    final reach = EdgeInsetsDirectional.only(start: 12, end: beside - 12);
    return StintRow(
      reach: reach,
      row: RetroDesktopPressable(
        key: ValueKey('plan-${task.id}'),
        onPressed: () => c.changeTasks([task.id], done: !task.done),
        checked: task.done,
        button: false,
        inside: true,
        alignment: AlignmentDirectional.centerStart,
        label: [
          w.text(task.title),
          c.projectName(task.project),
          if (running) w.runningTimer,
        ].join(w.listSeparator),
        child: ExcludeSemantics(
          child: Padding(
            padding: reach.add(const EdgeInsets.symmetric(vertical: 8)),
            child: Row(
              spacing: 12,
              children: [
                // As wide as the faces of the list under it.
                SizedBox(width: 32, child: Center(child: _Tick(task.done))),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        w.text(task.title),
                        style: t.textTheme.row.copyWith(
                          color: task.done ? t.colors.textSecondary : null,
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
                        style: t.textTheme.meta,
                      ),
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

/// A task's box, checked once it is done: the look's own, which the row presses.
class _Tick extends StatelessWidget {
  const _Tick(this.done);

  final bool done;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: IgnorePointer(
        child: SizedBox.square(
          dimension: 20,
          child: OverflowBox(
            maxWidth: double.infinity,
            maxHeight: double.infinity,
            alignment: AlignmentDirectional.centerStart,
            child: RetroDesktopCheckbox(
              value: done,
              onChanged: (_) {},
              semanticLabel: '',
            ),
          ),
        ),
      ),
    ),
  );
}
