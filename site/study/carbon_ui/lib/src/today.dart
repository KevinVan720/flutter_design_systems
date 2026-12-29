part of '../stint_carbon.dart';

extension _Today on _WorkspaceState {
  /// The register of all work, first what waits for Maya; beside it her own day:
  /// the timer, the plan and the week.
  Widget today() => Builder(
    builder: (context) {
      final phone = context.isPhone;
      return _Page(
        title: phone ? w.today : w.greeting,
        acts: phone
            ? [
                ?searchAct,
                Builder(
                  builder: (anchor) => _Tool(
                    CarbonIcons.add,
                    label: w.startNew,
                    onPressed: () => startNew(anchor),
                  ),
                ),
                // A phone's bar has no place for Settings.
                _Tool(
                  CarbonIcons.settings,
                  label: w.settings,
                  onPressed: () => go(Place.settings),
                ),
              ]
            : const [_TodayDate()],
        body: WhenReady(
          this,
          builder: (context) => LayoutBuilder(
            builder: (context, box) {
              final large = MediaQuery.textScalerOf(context).scale(1);
              final needs = NeedsYou(spot: needsSpot);
              final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
              final plan = KeyedSubtree(key: planSpot, child: const _Plan());
              Widget column(double gap, List<Widget> children) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: gap,
                children: children,
              );
              if (box.maxWidth / large >= 960) {
                // Eleven of the sixteen columns and five.
                return kit.beside(
                  column(32, [needs, const AtWorkNow()]),
                  column(32, [timer, plan, const _Week()]),
                  shares: (11, 5),
                );
              }
              if (box.maxWidth / large >= 600) {
                return column(32, [
                  needs,
                  kit.beside(timer, plan),
                  const AtWorkNow(),
                  const _Week(),
                ]);
              }
              return column(24, [
                needs,
                timer,
                plan,
                const AtWorkNow(),
                const _Week(),
              ]);
            },
          ),
        ),
      );
    },
  );
}

/// The day, at the end of the head.
class _TodayDate extends StatelessWidget {
  const _TodayDate();

  @override
  Widget build(BuildContext context) {
    final w = context.words;
    return Text(
      [w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot),
      style: context.type.bodyCompact01.copyWith(
        color: context.colors.textSecondary,
      ),
    );
  }
}

/// Maya's timer: how long it has run, on what, and how that stands against the
/// estimate; its two buttons are the tile's foot, as in a dialog of Carbon's.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final (:task, :choices, :next) = host.timer;
    final running = c.data.timer, active = running != null && task != null;
    final shown = active ? task : next, text = context.kit.text(context);

    void pick() => showCarbonCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          CarbonCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            icon: _ProjectMark(task.project, size: 20),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    return _Part(
      title: active ? w.runningTimer : w.stoppedTimer,
      end: active ? Text(w.since(running.start)) : null,
      child: _Tile(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Elapsed(active: active),
                  const SizedBox(height: 8),
                  Text(
                    shown == null ? w.noTimerTasks : w.text(shown.title),
                    style: text.name,
                  ),
                  if (shown != null)
                    Text(c.projectName(shown.project), style: text.quiet),
                  if (active)
                    StreamBuilder<DateTime>(
                      stream: c.ticks(const Duration(minutes: 1)),
                      initialData: c.repository.now(),
                      builder: (context, now) =>
                          switch (c.estimateAt(now.data!)) {
                            (:final spent, :final estimate)? => Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 4,
                                children: [
                                  CarbonProgressBar(
                                    small: true,
                                    value: estimate == 0
                                        ? 1
                                        : math.min(1, spent / estimate),
                                    color: spent > estimate
                                        ? context.colors.supportError
                                        : null,
                                    semanticLabel: w.estimateHeading,
                                  ),
                                  Text(
                                    w.spentOfEstimate(spent, estimate),
                                    style: text.quiet,
                                  ),
                                ],
                              ),
                            ),
                            null => const SizedBox.shrink(),
                          },
                    ),
                ],
              ),
            ),
            _Foot(
              CarbonButton(
                expand: true,
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.switchTask),
              ),
              CarbonButton.primary(
                expand: true,
                onPressed: active
                    ? c.stopTimer
                    : next == null
                    ? null
                    : () => c.track(next.id),
                child: Text(active ? w.stopTimer : w.startTimer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two buttons that are the foot of a tile together.
class _Foot extends StatelessWidget {
  const _Foot(this.first, this.second);

  final Widget first, second;

  @override
  Widget build(BuildContext context) =>
      StintPair(spacing: 0, runSpacing: 1, first: first, second: second);
}

/// How long the timer has run.
class _Elapsed extends StatelessWidget {
  const _Elapsed({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, timer = c.data.timer;
    return _Ticks(
      builder: (now) {
        final value = w.elapsed(
          active && timer != null ? now.difference(timer.start) : Duration.zero,
        );
        return Semantics(
          container: true,
          identifier: 'stint-elapsed',
          label: w.elapsedLabel(value),
          excludeSemantics: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              // Its digits read left to right in every language.
              textDirection: TextDirection.ltr,
              maxLines: 1,
              style: context.type.heading07.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
                color: active ? null : context.colors.textHelper,
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The week so far: what it comes to and how much of its target that is.
class _Week extends StatelessWidget {
  const _Week();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, host = context.host;
    final text = context.kit.text(context);
    final total = c.totalMinutes(mondayOf(studyToday));
    final target = c.settings.weekTarget;
    return _Part(
      title: w.hoursThisWeek,
      child: RawButton(
        onPressed: () => host.showThisWeek(),
        semanticLabel: [
          w.ofTarget(total, target),
          w.hoursThisWeek,
        ].join(w.listSeparator),
        excludeSemantics: true,
        builder: (context, states, _) => ColoredBox(
          color: context.colors.layer01,
          child: _Lit(
            states,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(w.duration(total), style: context.type.heading04),
                  CarbonProgressBar(
                    small: true,
                    value: math.min(1, total / math.max(1, target)),
                    semanticLabel: w.hoursThisWeek,
                  ),
                  Text(w.toTarget(total, target), style: text.quiet),
                ],
              ),
            ),
          ),
        ),
      ),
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
    return _Part(
      title: w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      child: tasks.isEmpty
          ? _Tile(
              child: Text(
                w.noTasksToday,
                style: context.kit.text(context).quiet,
              ),
            )
          : ColoredBox(
              color: context.colors.layer01,
              // Tab walks the whole list before what is under it.
              child: FocusTraversalGroup(
                child: StintGripList(
                  builder: (row) => CarbonReorderableList<Task>(
                    style: const CarbonStyle(
                      padding: WidgetStatePropertyAll(EdgeInsets.zero),
                      // Its own lines begin after the grips.
                      side: WidgetStatePropertyAll(BorderSide.none),
                    ),
                    items: tasks,
                    labelOf: (task) => w.text(task.title),
                    onReorder: c.movePlan,
                    itemBuilder: (_, task) => row(
                      (beside) => _PlanRow(
                        task,
                        beside: beside,
                        isFirst: task.id == tasks.first.id,
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

/// Carbon's checkbox as a picture: the row round it is what is pressed.
class _CheckPicture extends StatelessWidget {
  const _CheckPicture(this.value);

  final bool value;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 16,
    // Its own room for a finger is the row's here.
    child: OverflowBox(
      maxWidth: 48,
      maxHeight: 48,
      child: ExcludeFocus(
        child: IgnorePointer(
          child: ExcludeSemantics(
            child: CarbonCheckbox(value: value, onChanged: (_) {}),
          ),
        ),
      ),
    ),
  );
}

class _PlanRow extends StatelessWidget {
  const _PlanRow(this.task, {required this.beside, required this.isFirst});

  final Task task;

  /// What the list keeps beside the row: its grip and its own padding.
  final double beside;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context);
    final running = c.data.timer?.taskId == task.id;
    // The row lights under its grip too.
    return StintRow(
      reach: EdgeInsetsDirectional.only(start: beside),
      row: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: isFirst
              ? null
              : Border(top: BorderSide(color: context.colors.borderSubtle01)),
        ),
        child: MergeSemantics(
          key: ValueKey('plan-${task.id}'),
          child: Semantics(
            checked: task.done,
            child: CarbonListTile(
              onTap: () => c.changeTasks([task.id], done: !task.done),
              showChevron: false,
              style: CarbonStyle(
                padding: WidgetStatePropertyAll(
                  EdgeInsetsDirectional.fromSTEB(beside, 8, 16, 8),
                ),
              ),
              leading: _CheckPicture(task.done),
              title: Text(
                w.text(task.title),
                style: TextStyle(
                  color: task.done ? text.faint : null,
                  decoration: task.done ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: Text(
                [
                  c.projectName(task.project),
                  if (running) w.runningTimer,
                ].join(w.dot),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
