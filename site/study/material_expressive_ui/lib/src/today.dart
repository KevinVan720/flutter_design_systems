part of '../stint_material_expressive.dart';

extension _Today on _WorkspaceState {
  /// What waits for Maya; beside it the timer in bloom, and her plan under it.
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
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 820;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = phone
                ? NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const NeedsYou());
            final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 32,
              children: children,
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 40,
                    children: [
                      Expanded(child: column([needs, const AtWorkNow()])),
                      SizedBox(width: 380, child: column([timer, plan])),
                    ],
                  )
                : column([timer, needs, plan, const AtWorkNow()]);
          },
        ),
      ),
    );
  }
}

/// The timer: a large flower that turns with the seconds and has more petals the
/// longer it runs, its time in the middle; its task and the two things to do with
/// it under it. Over the estimate its colour changes. Stopped, it is a quiet
/// circle with the task it would start.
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
    final colors = context.colors, type = context.type;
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

    final figure = each((now) {
      final elapsed = running == null
          ? Duration.zero
          : now.difference(running.start);
      final spent = active ? c.estimateAt(now) : null;
      final over = spent != null && spent.spent > spent.estimate;
      final (ground, ink) = !active
          ? (colors.surfaceContainerHigh, colors.onSurfaceVariant)
          : over
          ? (colors.tertiaryContainer, colors.onTertiaryContainer)
          : (colors.primaryContainer, colors.onPrimaryContainer);
      final value = w.elapsed(elapsed);
      return _TurningFigure(
        elapsed: active ? elapsed : null,
        color: ground,
        child: Semantics(
          identifier: 'stint-elapsed',
          label: w.elapsedLabel(value),
          excludeSemantics: true,
          child: FractionallySizedBox(
            widthFactor: .68,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                textDirection: TextDirection.ltr,
                style: type.displayMediumEmphasized.copyWith(
                  color: ink,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      );
    }, const Duration(seconds: 1));

    final about = Column(
      spacing: 2,
      children: [
        Text(
          shown == null ? w.noTimerTasks : w.text(shown.title),
          textAlign: TextAlign.center,
          style: type.titleLargeEmphasized,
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
            textAlign: TextAlign.center,
            style: context.kit.text(context).quiet,
          ),
          const Duration(minutes: 1),
        ),
      ],
    );

    final start = ExpressiveFilledButton(
      size: ExpressiveButtonSize.medium,
      icon: ExpressiveIcon(
        active ? ExpressiveSymbols.stop : ExpressiveSymbols.playArrow,
        selected: true,
      ),
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    final turn = ExpressiveFilledButton.tonal(
      size: ExpressiveButtonSize.medium,
      onPressed: choices.isEmpty
          ? null
          : () => _pick(
              context,
              choices,
              (task) => active ? c.track(task.id) : host.queue(task.id),
            ),
      child: Text(w.switchTask, textAlign: TextAlign.center),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: context.isPhone ? 264 : 320),
            child: AspectRatio(aspectRatio: 1, child: figure),
          ),
        ),
        const SizedBox(height: 16),
        about,
        const SizedBox(height: 16),
        if (largeText(context))
          StintPair(first: turn, second: start)
        else
          ExpressiveButtonGroup(
            size: ExpressiveButtonSize.medium,
            expand: true,
            children: [turn, start],
          ),
      ],
    );
  }
}

/// The day's plan in Maya's order: a press checks a task off, and its figure
/// opens; its grip moves it, or a long press anywhere on it, or Alt and an arrow.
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
          _Group(padding: const EdgeInsets.all(20), child: Text(w.noTasksToday))
        else
          // Tab walks the whole list before what is under it.
          FocusTraversalGroup(
            child: RawReorderableList<Task>(
              items: tasks,
              shrinkWrap: true,
              keyOf: (task) => task.id,
              labelOf: (task) => w.text(task.title),
              onReorder: c.movePlan,
              proxyDecorator: (child, _, _) => _Lifted(child: child),
              itemBuilder: (context, task, reorder) {
                final running = c.data.timer?.taskId == task.id;
                final last = reorder.index == tasks.length - 1;
                return Padding(
                  key: ValueKey('plan-${task.id}'),
                  padding: EdgeInsets.only(bottom: last ? 0 : _Rows.gap),
                  child: _InRows(
                    first: reorder.index == 0,
                    last: last,
                    child: _Row(
                      leading: _Bloom(done: task.done),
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
                          child: ExpressiveIcon(
                            ExpressiveSymbols.dragIndicator,
                            size: 20,
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      onPressed: () =>
                          c.changeTasks([task.id], done: !task.done),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
