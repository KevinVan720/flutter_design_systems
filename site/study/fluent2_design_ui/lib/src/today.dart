part of '../stint_fluent2_design.dart';

extension _Today on _WorkspaceState {
  /// What waits for Maya and who is at work; beside them the timer and her plan.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.greeting,
      facts: '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: searchSpot, child: search),
        if (phone) ...[
          Builder(
            builder: (anchor) =>
                _SignAct(StudioSign.add, w.startNew, () => startNew(anchor)),
          ),
          // A phone's bar of places has none for Settings.
          _SignAct(StudioSign.settings, w.settings, () => go(Place.settings)),
        ],
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final wide =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 760;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = phone
                ? NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const NeedsYou());
            final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 24,
              children: children,
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 24,
                    children: [
                      Expanded(child: column([needs, const AtWorkNow()])),
                      SizedBox(width: 352, child: column([timer, plan])),
                    ],
                  )
                : column([timer, needs, plan, const AtWorkNow()]);
          },
        ),
      ),
    );
  }
}

/// The timer: its time, the task it runs on, how much of the estimate is gone, and
/// the two things to do with it. Stopped, it names the task it would start.
class _Timer extends StatelessWidget {
  const _Timer();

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
              leading: _ProjectMark(task.project, size: 24),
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
    final colors = context.colors, text = context.kit.text(context);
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

    Widget start({required bool wide}) => Fluent2Button(
      appearance: Fluent2ButtonAppearance.primary,
      size: _sizeOf(context),
      expand: wide,
      icon: active ? const _StopSign() : const Fluent2Icon(Fluent2Icons.play),
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    Widget turn({required bool wide}) => Fluent2Button(
      size: _sizeOf(context),
      expand: wide,
      onPressed: choices.isEmpty
          ? null
          : () => _pick(
              context,
              choices,
              (task) => active ? c.track(task.id) : host.queue(task.id),
            ),
      child: Text(w.switchTask),
    );

    return _Plate(
      // On a phone as much as the questions' cards have.
      padding: EdgeInsets.all(context.isPhone ? 16 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          each((now) {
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
                  style: context.t.largeTitle.tabular.c(
                    active
                        ? colors.neutralForeground1
                        : colors.neutralForeground3,
                  ),
                ),
              ),
            );
          }, const Duration(seconds: 1)),
          const SizedBox(height: 8),
          Text(
            shown == null ? w.noTimerTasks : w.text(shown.title),
            style: context.t.subtitle2,
          ),
          const SizedBox(height: 2),
          each((now) {
            final spent = active ? c.estimateAt(now) : null;
            final over = spent != null && spent.spent > spent.estimate;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  [
                    if (active) ...[
                      c.projectName(task.project),
                      if (spent != null)
                        w.spentOfEstimate(spent.spent, spent.estimate)
                      else
                        w.since(running.start),
                    ] else
                      w.stoppedTimer,
                  ].join(w.dot),
                  style: text.quiet,
                ),
                if (spent != null) ...[
                  const SizedBox(height: 12),
                  ExcludeSemantics(
                    child: Fluent2ProgressBar(
                      thickness: Fluent2ProgressThickness.large,
                      value: (spent.spent / math.max(1, spent.estimate)).clamp(
                        0,
                        1,
                      ),
                      color: over
                          ? Fluent2ProgressColor.warning
                          : Fluent2ProgressColor.brand,
                    ),
                  ),
                ],
              ],
            );
          }, const Duration(minutes: 1)),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, box) => box.maxWidth > 420 && !largeText(context)
                ? Row(
                    spacing: 8,
                    children: [start(wide: false), turn(wide: false)],
                  )
                : StintPair(
                    first: start(wide: true),
                    second: turn(wide: true),
                    measureFirst: start(wide: false),
                    measureSecond: turn(wide: false),
                  ),
          ),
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
        if (tasks.isEmpty)
          _Plate(padding: const EdgeInsets.all(16), child: Text(w.noTasksToday))
        else
          _Plate(
            // Tab walks the whole list before what is under it.
            child: FocusTraversalGroup(
              child: RawReorderableList<Task>(
                items: tasks,
                shrinkWrap: true,
                keyOf: (task) => task.id,
                labelOf: (task) => w.text(task.title),
                onReorder: c.movePlan,
                proxyDecorator: (child, _, _) =>
                    _Plate(raised: true, child: child),
                itemBuilder: (context, task, reorder) {
                  final running = c.data.timer?.taskId == task.id;
                  return _Ruled(
                    key: ValueKey('plan-${task.id}'),
                    first: reorder.index == 0,
                    child: _Row(
                      leading: ExcludeSemantics(
                        // As wide as the faces of the list under it.
                        child: SizedBox(
                          width: 32,
                          child: Center(
                            child: Fluent2CompletionCheck(
                              value: task.done,
                              semanticLabel: '',
                              readOnly: true,
                            ),
                          ),
                        ),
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
                      act: reorder.handle(
                        Padding(
                          padding: const EdgeInsets.all(10),
                          child: _Grip(
                            color: context.colors.neutralForeground4,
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

/// The dots by which a row is taken.
class _Grip extends StatelessWidget {
  const _Grip({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 20,
    height: 20,
    child: CustomPaint(painter: _GripPainter(color)),
  );
}

class _GripPainter extends CustomPainter {
  const _GripPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (final x in const [7.5, 12.5]) {
      for (final y in const [5.0, 10.0, 15.0]) {
        canvas.drawCircle(Offset(x, y), 1.25, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_GripPainter old) => old.color != color;
}
