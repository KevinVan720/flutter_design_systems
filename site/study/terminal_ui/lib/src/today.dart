part of '../stint_terminal.dart';

extension _Today on _WorkspaceState {
  /// The day on one screen: what the timer runs on over its whole width, what
  /// waits for Maya under it, and beside that her plan and who is at work.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.today,
      facts: '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: commandSpot, child: search),
        // A phone's bar has no place for New and for Settings.
        if (phone) ...[
          Builder(
            builder: (anchor) => _SignKey(
              _signs[StudioSign.add]!,
              label: w.startNew,
              onPressed: () => startNew(anchor),
            ),
          ),
          _SignKey(
            _signs[StudioSign.settings]!,
            label: w.settings,
            onPressed: () => go(Place.settings),
          ),
        ],
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final grid = context.termGrid;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = phone
                ? NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const NeedsYou());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            );
            return column([
              Padding(
                padding: EdgeInsets.symmetric(horizontal: grid.cols(2)),
                child: Semantics(
                  header: true,
                  child: Text(w.greeting, style: context.termTheme.boldStyle),
                ),
              ),
              KeyedSubtree(key: timerSpot, child: const _TimerPane()),
              if (grid.colsIn(box.maxWidth) >= 90)
                _Beside(
                  [
                    needs,
                    column([plan, const AtWorkNow()]),
                  ],
                  shares: const [8, 5],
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

/// The timer: what it runs on, how long, and how much of the task's estimate
/// that is, a bar of blocks as wide as the pane. Stopped, it stays, with the
/// task it would start.
class _TimerPane extends StatelessWidget {
  const _TimerPane();

  @override
  Widget build(BuildContext context) {
    final host = context.terminal, c = context.crew.c, w = c.words;
    final ink = context.termTheme, grid = context.termGrid;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    final about = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: grid.cellWidth,
      children: [
        ExcludeSemantics(
          child: Text(
            active ? context.termGlyphs.filled : context.termGlyphs.hollow,
            style: TextStyle(color: active ? ink.success : ink.dim),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                shown == null ? w.noTimerTasks : w.text(shown.title),
                style: ink.boldStyle,
              ),
              Facts([
                if (shown != null) c.projectName(shown.project),
                if (active) w.since(running.start),
              ]),
            ],
          ),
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
            style: ink.displayStyle.copyWith(color: active ? null : ink.dim),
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
    final spent = StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(minutes: 1)),
      initialData: c.repository.now(),
      builder: (context, now) => switch (c.estimateAt(now.data!)) {
        final spent? when active => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LayoutBuilder(
              builder: (context, box) => TermProgressBar(
                value: (spent.spent / spent.estimate).clamp(0.0, 1.0),
                cols: grid.colsIn(box.maxWidth),
                showPercent: false,
                color: spent.spent > spent.estimate ? ink.warning : null,
                semanticLabel: w.againstEstimate,
              ),
            ),
            Facts([w.spentOfEstimate(spent.spent, spent.estimate)]),
          ],
        ),
        _ => const SizedBox.shrink(),
      },
    );
    final keys = Wrap(
      spacing: grid.cellWidth,
      children: [
        active
            ? _Key(TermButton(label: Text(w.stopTimer), onPressed: c.stopTimer))
            : _Key(
                TermButton(
                  label: Text(w.startTimer),
                  onPressed: next == null ? null : () => c.track(next.id),
                ),
              ),
        _Key(
          TermButton(
            label: Text(w.switchTask),
            onPressed: choices.isEmpty ? null : host.switchKey,
          ),
        ),
      ],
    );

    return TermPane(
      title: Text(active ? w.runningTimer : w.stoppedTimer),
      child: LayoutBuilder(
        builder: (context, box) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (grid.colsIn(box.maxWidth) >= 74)
              Row(
                spacing: grid.cols(3),
                children: [
                  Expanded(child: about),
                  clock,
                  keys,
                ],
              )
            else if (largeText(context)) ...[
              about,
              Align(alignment: AlignmentDirectional.centerStart, child: clock),
            ] else
              Row(
                spacing: grid.cellWidth,
                children: [
                  Expanded(flex: 3, child: about),
                  Flexible(flex: 2, child: clock),
                ],
              ),
            spent,
            if (grid.colsIn(box.maxWidth) < 74) keys,
          ],
        ),
      ),
    );
  }
}

/// The day's plan in Maya's order: a press checks a task off; its grip moves
/// it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return TermPane(
      title: Text(w.todaysPlan),
      trailing: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      padding: EdgeInsets.zero,
      child: tasks.isEmpty
          ? Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.termGrid.cellWidth,
              ),
              child: Text(w.noTasksToday, style: context.termTheme.dimStyle),
            )
          // Tab walks the whole list before what is under it.
          : FocusTraversalGroup(
              child: TermReorderableList<Task>(
                items: tasks,
                labelOf: (task) => w.text(task.title),
                onReorder: c.movePlan,
                shrinkWrap: true,
                itemBuilder: (_, task) => _PlanRow(task),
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
    final ink = context.termTheme, grid = context.termGrid;
    final c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    return RawButton(
      key: ValueKey('plan-${task.id}'),
      onPressed: () => c.changeTasks([task.id], done: !task.done),
      checked: task.done,
      semanticLabel: [
        w.text(task.title),
        c.projectName(task.project),
        if (running) w.runningTimer,
      ].join(w.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) => TermCursorSpan(
        focus: states.contains(WidgetState.focused) ? 1 : 0,
        reach: 0,
        child: Builder(
          builder: (context) {
            final focused = states.contains(WidgetState.focused);
            final color = focused
                ? ink.onAccent
                : task.done
                ? ink.dim
                : ink.foreground;
            final over = !focused && states.contains(WidgetState.hovered);
            final quiet = focused ? ink.onAccent : ink.dim;
            return Padding(
              padding: EdgeInsetsDirectional.only(end: grid.cellWidth),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: grid.cellWidth,
                children: [
                  Text(
                    '[${task.done ? context.termGlyphs.checkbox : ' '}]',
                    style: ink.boldStyle.copyWith(color: color),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          w.text(task.title),
                          style: ink.textStyle.copyWith(
                            color: over ? ink.accent : color,
                            decoration: task.done
                                ? TextDecoration.lineThrough
                                : null,
                            decorationColor: color,
                          ),
                        ),
                        Text(
                          c.projectName(task.project),
                          style: ink.textStyle.copyWith(color: quiet),
                        ),
                      ],
                    ),
                  ),
                  if (running)
                    Text(
                      context.termGlyphs.filled,
                      style: TextStyle(color: focused ? quiet : ink.success),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
