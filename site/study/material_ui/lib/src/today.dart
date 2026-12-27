part of '../stint_material.dart';

extension _Today on _WorkspaceState {
  /// The timer across the page in the seed's own colour, then what waits for
  /// Maya, and beside that her plan.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.greeting,
      facts: '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: searchSpot, child: search),
        // A phone's bar of places has none for Settings.
        if (phone)
          _SignAct(StudioSign.settings, w.settings, () => go(Place.settings)),
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 800;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = phone
                ? NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const NeedsYou());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 32,
              children: children,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: [
                KeyedSubtree(key: timerSpot, child: const _TimerCard()),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 32,
                    children: [
                      Expanded(
                        flex: 8,
                        child: column([needs, const AtWorkNow()]),
                      ),
                      Expanded(flex: 5, child: plan),
                    ],
                  )
                else
                  column([needs, plan, const AtWorkNow()]),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The running timer: its task, how long, how much of the estimate is gone, and
/// the two things to do with it. Stopped, the card stays, a tone quieter, with
/// the task it would start.
class _TimerCard extends StatelessWidget {
  const _TimerCard();

  /// The tasks there are to work on, to choose the timer's from.
  Future<void> _pick(
    BuildContext context,
    List<Task> choices,
    ValueChanged<Task> onChosen,
  ) async {
    final c = context.crew.c, w = c.words;
    final groups = <String, List<_Found<Task>>>{};
    for (final task in choices) {
      groups
          .putIfAbsent(c.projectName(task.project), () => [])
          .add(
            _Found(
              task,
              w.text(task.title),
              leading: _ProjectMark(task.project, small: true),
              also: [c.projectName(task.project)],
            ),
          );
    }
    final chosen = await _find(
      context,
      hint: w.search,
      nothing: w.noMatches,
      groups: groups,
    );
    if (chosen != null) onChosen(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final colors = context.colors, type = context.type;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;
    final ground = active
        ? colors.primaryContainer
        : colors.surfaceContainerHigh;
    final ink = active ? colors.onPrimaryContainer : colors.onSurface;
    final quiet = type.bodyMedium!.copyWith(color: ink.withValues(alpha: .8));

    Widget each(Widget Function(DateTime now) builder, Duration every) =>
        running == null
        ? builder(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(every),
            initialData: c.repository.now(),
            builder: (_, now) => builder(now.data!),
          );

    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          style: type.titleLarge?.copyWith(color: ink),
        ),
        each(
          (now) => Text(
            [
              if (active) ...[
                c.projectName(task.project),
                if (c.estimateAt(now) case final spent?)
                  w.spentOfEstimate(spent.spent, spent.estimate)
                else
                  w.since(running.start),
              ] else
                w.stoppedTimer,
            ].join(w.dot),
            style: quiet,
          ),
          const Duration(minutes: 1),
        ),
      ],
    );
    final clock = each((now) {
      final value = w.elapsed(
        running == null ? Duration.zero : now.difference(running.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: type.displaySmall?.copyWith(
              color: ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    }, const Duration(seconds: 1));

    final start = FilledButton.icon(
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      icon: Icon(active ? Icons.stop : Icons.play_arrow),
      label: Text(active ? w.stopTimer : w.startTimer),
    );
    final turn = OutlinedButton(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: BorderSide(color: ink.withValues(alpha: .4)),
      ),
      onPressed: choices.isEmpty
          ? null
          : () => _pick(
              context,
              choices,
              (task) => active ? c.track(task.id) : host.queue(task.id),
            ),
      child: Text(w.switchTask, textAlign: TextAlign.center),
    );

    return AnimatedContainer(
      duration: context.still ? Duration.zero : Durations.medium2,
      curve: Easing.standard,
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: EdgeInsets.all(context.isPhone ? 20 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              final width =
                  box.maxWidth / MediaQuery.textScalerOf(context).scale(1);
              return width >= 680
                  ? Row(
                      spacing: 24,
                      children: [
                        clock,
                        Expanded(child: about),
                        Row(spacing: 8, children: [turn, start]),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        clock,
                        about,
                        StintPair(first: turn, second: start),
                      ],
                    );
            },
          ),
          // How much of the estimate is gone.
          if (active)
            each((now) {
              final spent = c.estimateAt(now);
              if (spent == null || spent.estimate == 0) {
                return const SizedBox.shrink();
              }
              return ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: _Spent(
                    spent.spent,
                    of: spent.estimate,
                    track: ink.withValues(alpha: .12),
                  ),
                ),
              );
            }, const Duration(minutes: 1)),
        ],
      ),
    );
  }
}

/// The day's plan in Maya's order: a press checks a task off; its grip moves it,
/// or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        _Heading(
          w.todaysPlan,
          trailing: tasks.isEmpty
              ? null
              : Text(
                  w.progress(tasks.where((t) => t.done).length, tasks.length),
                  style: context.kit.text(context).quiet,
                ),
        ),
        Card(
          child: tasks.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(w.noTasksToday),
                )
              // Tab walks the whole list before what is under it.
              : FocusTraversalGroup(
                  child: ReorderableListView.builder(
                    shrinkWrap: true,
                    primary: false,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    buildDefaultDragHandles: false,
                    itemCount: tasks.length,
                    onReorderItem: c.movePlan,
                    itemBuilder: (_, i) => _PlanRow(
                      tasks[i],
                      at: i,
                      key: ValueKey('plan-${tasks[i].id}'),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task, {required this.at, super.key});

  final Task task;
  final int at;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    void change() => c.changeTasks([task.id], done: !task.done);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowUp, alt: true): () =>
            c.movePlan(at, math.max(0, at - 1)),
        const SingleActivator(LogicalKeyboardKey.arrowDown, alt: true): () =>
            c.movePlan(at, at + 1),
      },
      child: ReorderableDelayedDragStartListener(
        index: at,
        child: Semantics(
          container: true,
          checked: task.done,
          label: [
            w.text(task.title),
            c.projectName(task.project),
            if (running) w.runningTimer,
          ].join(w.listSeparator),
          onTap: change,
          excludeSemantics: true,
          child: Material(
            type: MaterialType.transparency,
            child: ListTile(
              contentPadding: const EdgeInsetsDirectional.only(start: 8),
              horizontalTitleGap: 8,
              leading: ExcludeFocus(
                child: Checkbox(value: task.done, onChanged: (_) => change()),
              ),
              title: Text(
                w.text(task.title),
                style: task.done
                    ? TextStyle(
                        color: context.colors.onSurfaceVariant,
                        decoration: TextDecoration.lineThrough,
                      )
                    : null,
              ),
              subtitle: Text(
                [
                  c.projectName(task.project),
                  if (running) w.runningTimer,
                ].join(w.dot),
              ),
              trailing: ReorderableDragStartListener(
                index: at,
                child: MouseRegion(
                  cursor: SystemMouseCursors.grab,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Icon(
                      Icons.drag_indicator,
                      size: 20,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              onTap: change,
            ),
          ),
        ),
      ),
    );
  }
}
