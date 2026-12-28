part of '../stint_cupertino.dart';

extension _Today on _WorkspaceState {
  /// The timer as Clock has its stopwatch, then what waits for Maya, and beside
  /// that her plan as Reminders has a list.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.today,
      facts: w.greeting,
      date: '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
      acts: [
        // A phone's tabs have no place for New and for Settings.
        if (phone)
          Builder(
            builder: (anchor) =>
                _SignAct(StudioSign.add, w.startNew, () => startNew(anchor)),
          ),
        if (searchAct case final search?)
          KeyedSubtree(key: searchSpot, child: search),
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
            final timer = KeyedSubtree(
              key: timerSpot,
              child: const _Stopwatch(),
            );
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 28,
              children: children,
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(
                        flex: 7,
                        child: column([needs, const AtWorkNow()]),
                      ),
                      Expanded(flex: 5, child: column([timer, plan])),
                    ],
                  )
                : column([timer, needs, plan, const AtWorkNow()]);
          },
        ),
      ),
    );
  }
}

/// The running timer: its thin figures, what it runs on, and the two things to
/// do with it. Stopped, the group stays, with the task it would start.
class _Stopwatch extends StatelessWidget {
  const _Stopwatch();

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
              leading: _ProjectMark(task.project),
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
    final kit = context.kit;
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    Widget each(Widget Function(DateTime now) builder, Duration every) =>
        running == null
        ? builder(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(every),
            initialData: c.repository.now(),
            builder: (_, now) => builder(now.data!),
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
          child: Text(
            value,
            textDirection: TextDirection.ltr,
            style: context
                .type(64, FontWeight.w200)
                .copyWith(
                  height: 1.15,
                  letterSpacing: -1,
                  color: active ? null : context.quiet,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ),
      );
    }, const Duration(seconds: 1));

    final start = kit.button(
      context,
      active ? w.stopTimer : w.startTimer,
      active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      act: active ? StudioAct.danger : StudioAct.main,
      sign: Icon(
        active ? CupertinoIcons.stop_fill : CupertinoIcons.play_fill,
        size: 16,
      ),
      wide: true,
    );
    final turn = kit.button(
      context,
      w.switchTask,
      choices.isEmpty
          ? null
          : () => _pick(
              context,
              choices,
              (task) => active ? c.track(task.id) : host.queue(task.id),
            ),
      wide: true,
    );

    return _Group(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          clock,
          const SizedBox(height: 4),
          Text(
            shown == null ? w.noTimerTasks : w.text(shown.title),
            textAlign: TextAlign.center,
            style: context.type(17, FontWeight.w600),
          ),
          const SizedBox(height: 2),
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
              textAlign: TextAlign.center,
              style: context.type(15).copyWith(color: context.quiet),
            ),
            const Duration(minutes: 1),
          ),
          const SizedBox(height: 16),
          StintPair(first: turn, second: start, spacing: 12),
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
      spacing: 10,
      children: [
        _Heading(
          w.todaysPlan,
          trailing: tasks.isEmpty
              ? null
              : Text(
                  w.progress(tasks.where((t) => t.done).length, tasks.length),
                  style: context.type(15).copyWith(color: context.quiet),
                ),
        ),
        if (tasks.isEmpty)
          _Group(
            padding: const EdgeInsets.all(16),
            child: Text(w.noTasksToday, style: context.type(17)),
          )
        else
          _Group(
            // Tab walks the whole list before what is under it.
            child: FocusTraversalGroup(
              child: RawReorderableList<Task>(
                items: tasks,
                shrinkWrap: true,
                keyOf: (task) => task.id,
                labelOf: (task) => w.text(task.title),
                onReorder: c.movePlan,
                proxyDecorator: (child, _, _) => _Raised(child: child),
                itemBuilder: (context, task, reorder) {
                  final running = c.data.timer?.taskId == task.id;
                  return _InRows(
                    first: reorder.index == 0,
                    child: _Row(
                      key: ValueKey('plan-${task.id}'),
                      leading: Icon(
                        task.done
                            ? CupertinoIcons.check_mark_circled_solid
                            : CupertinoIcons.circle,
                        size: 26,
                        color: task.done
                            ? context.accent
                            : context.ios(CupertinoColors.systemGrey2),
                      ),
                      title: w.text(task.title),
                      facts: [
                        c.projectName(task.project),
                        if (running) w.runningTimer,
                      ].join(w.dot),
                      label: [
                        w.text(task.title),
                        c.projectName(task.project),
                        if (running) w.runningTimer,
                      ].join(w.listSeparator),
                      done: task.done,
                      checked: task.done,
                      act: reorder.handle(
                        Padding(
                          // As far from the card's edge as all in it.
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            6,
                            10,
                            14,
                            10,
                          ),
                          child: Icon(
                            CupertinoIcons.line_horizontal_3,
                            size: 22,
                            color: context.ios(CupertinoColors.systemGrey2),
                          ),
                        ),
                      ),
                      onPressed: () =>
                          c.changeTasks([task.id], done: !task.done),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
