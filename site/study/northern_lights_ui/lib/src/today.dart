part of '../stint_northern_lights.dart';

extension _Today on _WorkspaceState {
  /// The office this morning: on one side what waits, in grey; on the other
  /// everybody who is at work: Maya's timer first, with the whole sky in it, and
  /// the agents each with their own colours of it.
  Widget today() => _Page(
    bar: _Bar(
      title: w.greeting,
      facts: [w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot),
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
                    Expanded(
                      flex: 7,
                      child: PagePart(child: column([needs, plan])),
                    ),
                    Expanded(
                      flex: 5,
                      child: PagePart(
                        child: column([timer, const AtWorkNow()]),
                      ),
                    ),
                  ],
                )
              : column([timer, needs, const AtWorkNow(), plan]);
        },
      ),
    ),
  );
}

/// Maya's timer. While it runs a curtain of light hangs in it, and a line fills as
/// the task's time is used, with a notch at the estimate once that is past.
/// Stopped, it is as grey as the rest.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final host = context.host, kit = context.kit, text = kit.text(context);
    final theme = context.aurora;
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showAuroraCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          AuroraCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    Duration past(DateTime now) =>
        running == null ? Duration.zero : now.difference(running.start);
    Widget ticking(Widget Function(DateTime now) build) => running == null
        ? build(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => build(now.data!),
          );

    final digits = ticking((now) {
      final elapsed = w.elapsed(past(now));
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(elapsed),
        excludeSemantics: true,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            elapsed,
            maxLines: 1,
            softWrap: false,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.display.copyWith(
              fontSize: 56,
              height: 1.1,
              color: active ? theme.colors.ink : theme.colors.inkMuted,
              fontVariations: const [FontVariation.weight(300)],
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    });
    final slot = ticking(
      (now) => _Track(
        live: active,
        spent: past(now).inSeconds / 60,
        estimate: (shown?.estimate ?? 0).toDouble(),
      ),
    );
    final words = shown == null
        ? Text(w.noTimerTasks, style: text.quiet)
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(active ? w.runningTimer : w.stoppedTimer, style: text.quiet),
              Text(w.text(shown.title), style: text.title),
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
            sign: const AuroraIcon(AuroraIcons.stop),
            wide: wide,
          )
        : kit.button(
            context,
            w.startTimer,
            next == null ? null : () => c.track(next.id),
            act: StudioAct.main,
            sign: const AuroraIcon(AuroraIcons.play),
            wide: wide,
          );
    Widget other({bool wide = false}) => kit.button(
      context,
      w.switchTask,
      choices.isEmpty ? null : pick,
      wide: wide,
    );
    final acts = StintPair(
      spacing: 12,
      first: turn(wide: true),
      second: other(wide: true),
      measureFirst: turn(),
      measureSecond: other(),
    );
    return _Panel(
      sky: [if (active) 'maya'],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [words, digits, slot, acts],
      ),
    );
  }
}

/// A line filled as far as [spent] goes. It ends at the [estimate], or, once that
/// is past, at the next round time with a notch where the estimate was.
class _Track extends StatelessWidget {
  const _Track({
    required this.spent,
    required this.estimate,
    this.mark,
    this.live = false,
  });

  /// In minutes.
  final double spent, estimate;

  /// Where a notch stands on it, rather than at an estimate that is past.
  final double? mark;

  /// Whether it is filling right now.
  final bool live;

  @override
  Widget build(BuildContext context) {
    final over = estimate > 0 && spent > estimate;
    final end = over || estimate == 0
        ? const [30, 60, 120, 240, 480, 960]
              .firstWhere((minutes) => minutes >= spent, orElse: () => 1440)
              .toDouble()
        : estimate;
    final notch = mark ?? (over ? estimate : null);
    return ExcludeSemantics(
      child: SizedBox(
        height: 14,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AuroraProgressBar(
              style: live ? null : context.unlit,
              value: (spent / end).clamp(0, 1),
            ),
            if (notch != null)
              Align(
                alignment: AlignmentDirectional(2 * notch / end - 1, 0),
                child: ColoredBox(
                  color: context.aurora.colors.ink,
                  child: const SizedBox(width: 2, height: 14),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The day's plan in Maya's order. A press checks a task off, or takes that back;
/// its grip moves it, or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final colors = context.aurora.colors;
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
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
          Text(w.noTasksToday, style: context.kit.text(context).quiet)
        else
          // Tab walks the whole list before what is under it.
          FocusTraversalGroup(
            child: RawReorderableList<Task>(
              items: tasks,
              keyOf: (task) => task.id,
              labelOf: (task) => w.text(task.title),
              onReorder: c.movePlan,
              shrinkWrap: true,
              proxyDecorator: (child, _, _) => _Panel(
                floats: true,
                radius: 16,
                padding: EdgeInsets.zero,
                child: child,
              ),
              itemBuilder: (context, task, place) => StintRow(
                key: ValueKey('plan-${task.id}'),
                reach: const EdgeInsets.symmetric(horizontal: 10),
                row: _PlanLine(task),
                control: place.buildHandle(
                  (context, states, _) => MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: SizedBox.square(
                      dimension: 40,
                      child: Align(
                        // Its dots end where the words over the list do.
                        alignment: const AlignmentDirectional(1.8, 0),
                        child: AuroraIcon(
                          AuroraIcons.dragHandle,
                          size: 22,
                          color: states.contains(WidgetState.focused)
                              ? colors.ink
                              : colors.inkMuted,
                        ),
                      ),
                    ),
                  ),
                ),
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
    final c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    return MergeSemantics(
      child: Semantics(
        checked: task.done,
        child: AuroraListTile(
          onTap: () => c.changeTasks([task.id], done: !task.done),
          semanticLabel: [
            w.text(task.title),
            c.projectName(task.project),
            if (running) w.runningTimer,
          ].join(w.listSeparator),
          leading: ExcludeSemantics(
            child: IgnorePointer(
              child: ExcludeFocus(
                child: RawTapTargetScope(
                  targets: const RawTapTargets(
                    touch: Size.zero,
                    pointer: Size.zero,
                  ),
                  child: AuroraCheckbox(
                    style: context.unlit,
                    value: task.done,
                    onChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
          title: Text(
            w.text(task.title),
            style: task.done
                ? TextStyle(
                    color: context.aurora.colors.inkMuted,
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
          trailing: const StintRowSpace(),
        ),
      ),
    );
  }
}
