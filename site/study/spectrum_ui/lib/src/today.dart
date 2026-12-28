part of '../stint_spectrum.dart';

extension _Today on _WorkspaceState {
  /// What waits for Maya on the sheet; her own day, the timer and the plan, on
  /// the one beside it.
  Widget today() {
    final phone = context.isPhone;
    return LayoutBuilder(
      builder: (context, box) {
        final sided = _Workbench.fits(context, box.maxWidth);
        // Together the questions are higher than the window: the tour points at
        // the first.
        final needs = NeedsYou(spot: needsSpot);
        final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
        final plan = KeyedSubtree(key: planSpot, child: const _Plan());
        Widget column(List<Widget> children, {double gap = 32}) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: children,
        );
        final page = _Page(
          bar: _barOf(
            context,
            title: w.today,
            acts: [
              if (searchAct case final search?)
                KeyedSubtree(key: commandSpot, child: search),
              Builder(
                builder: (anchor) => kit.signButton(
                  context,
                  StudioSign.add,
                  w.startNew,
                  () => startNew(anchor),
                ),
              ),
              // A phone's bar has no place for Settings.
              kit.signButton(
                context,
                StudioSign.settings,
                w.settings,
                () => go(Place.settings),
              ),
            ],
          ),
          head: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Facts([
                if (!phone) w.today,
                w.weekday(studyToday),
                w.shortDate(studyToday),
              ]),
              Semantics(
                header: true,
                child: Text(w.greeting, style: context.type.heading.l),
              ),
            ],
          ),
          body: WhenReady(
            this,
            builder: (context) => sided
                ? column([needs, const AtWorkNow()])
                : column([
                    SpectrumCard(
                      variant: SpectrumCardVariant.secondary,
                      size: SpectrumSize.l,
                      child: timer,
                    ),
                    needs,
                    plan,
                    const AtWorkNow(),
                  ], gap: phone ? 24 : 32),
          ),
        );
        return _Workbench(
          page: page,
          side: !sided || c.state != DataState.ready
              ? null
              : column([
                  timer,
                  const SpectrumDivider(size: SpectrumDividerSize.s),
                  plan,
                ], gap: 24),
        );
      },
    );
  }
}

/// Maya's timer: how long it has run, on what, and how that stands against the
/// estimate. Stopped, it offers the task it would start.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final host = context.host, kit = context.kit, text = kit.text(context);
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showSpectrumCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          SpectrumCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    Widget clock(DateTime now) {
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
            style: context.type.heading.xxl.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: active ? null : context.colors.subdued,
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(active ? w.runningTimer : w.stoppedTimer, style: text.quiet),
            if (running == null)
              clock(c.repository.now())
            else
              StreamBuilder<DateTime>(
                stream: c.ticks(const Duration(seconds: 1)),
                initialData: c.repository.now(),
                builder: (_, now) => clock(now.data!),
              ),
            if (active) Facts([w.since(running.start)]),
          ],
        ),
        if (shown != null)
          Row(
            spacing: 12,
            children: [
              kit.projectMark(context, shown.project, small: true),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(w.text(shown.title), style: text.name),
                    Facts([c.projectName(shown.project)]),
                  ],
                ),
              ),
            ],
          )
        else
          Text(w.noTimerTasks, style: text.quiet),
        if (active)
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) => switch (c.estimateAt(now.data!)) {
              (:final spent, :final estimate)? => SpectrumMeter(
                size: SpectrumSize.s,
                labelText: w.estimateHeading,
                valueText: w.spentOfEstimate(spent, estimate),
                value: estimate == 0 ? 1 : (spent / estimate).clamp(0.0, 1.0),
                tone: spent > estimate
                    ? SpectrumTone.notice
                    : SpectrumTone.informative,
              ),
              null => const SizedBox.shrink(),
            },
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SpectrumButton(
              icon: SpectrumIcon(
                active ? SpectrumIcons.stopProcessing : SpectrumIcons.play,
              ),
              onPressed: active
                  ? c.stopTimer
                  : next == null
                  ? null
                  : () => c.track(next.id),
              child: Text(active ? w.stopTimer : w.startTimer),
            ),
            SpectrumButton(
              variant: SpectrumButtonVariant.secondary,
              icon: const SpectrumIcon(SpectrumIcons.switchHorizontal),
              onPressed: choices.isEmpty ? null : pick,
              child: Text(w.switchTask),
            ),
          ],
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
    final text = context.kit.text(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        _Heading(
          w.todaysPlan,
          end: tasks.isEmpty
              ? null
              : Text(
                  w.progress(tasks.where((t) => t.done).length, tasks.length),
                ),
        ),
        if (tasks.isEmpty)
          Text(w.noTasksToday, style: text.body)
        else
          // Tab walks the whole list before what is under it.
          FocusTraversalGroup(
            child: SpectrumReorderableList<Task>(
              // Its grips stand where the words over it begin.
              style: const SpectrumStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(vertical: 4),
                ),
              ),
              items: tasks,
              keyOf: (task) => task.id,
              labelOf: (task) => w.text(task.title),
              onReorder: c.movePlan,
              itemBuilder: (_, task) => _PlanRow(task),
            ),
          ),
      ],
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
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: SpectrumCheckbox(
        key: ValueKey('plan-${task.id}'),
        value: task.done,
        onChanged: (_) => c.changeTasks([task.id], done: !task.done),
        label: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              w.text(task.title),
              style: text.row.copyWith(
                color: task.done ? text.faint : null,
                decoration: task.done ? TextDecoration.lineThrough : null,
              ),
            ),
            Facts([c.projectName(task.project), if (running) w.runningTimer]),
          ],
        ),
      ),
    );
  }
}
