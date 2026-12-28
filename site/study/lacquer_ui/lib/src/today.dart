part of '../stint_lacquer.dart';

extension _Today on _WorkspaceState {
  /// The clock over the desk, the letters that wait for Maya under it, and beside
  /// them the day's programme.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.greeting,
      facts: [
        if (!phone) w.today,
        w.weekday(studyToday),
        w.shortDate(studyToday),
      ].join(w.dot),
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: commandSpot, child: search),
        if (!beside)
          Builder(
            builder: (anchor) => kit.signButton(
              context,
              StudioSign.add,
              w.startNew,
              () => startNew(anchor),
            ),
          ),
        // A phone's bar has no place for Settings.
        if (phone)
          kit.signButton(
            context,
            StudioSign.settings,
            w.settings,
            () => go(Place.settings),
          ),
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final facing =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >= 780;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = phone
                ? NeedsYou(spot: needsSpot)
                : KeyedSubtree(key: needsSpot, child: const NeedsYou());
            final timer = KeyedSubtree(
              key: timerSpot,
              child: const _RunningTask(),
            );
            final plan = KeyedSubtree(
              key: planSpot,
              child: const _DayProgramme(),
            );
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LacquerSpacing.regular,
              children: children,
            );
            return facing
                ? kit.beside(
                    column([timer, needs]),
                    column([plan, const _AtWork()]),
                    shares: (6, 5),
                  )
                : column([timer, needs, plan, const _AtWork()]);
          },
        ),
      ),
    );
  }
}

/// Today's plan as the house's programme, in Maya's order, added up at the foot. A
/// press ticks a task off; its grip moves it, or a long press anywhere on it, or
/// Alt and an arrow.
class _DayProgramme extends StatelessWidget {
  const _DayProgramme();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final t = context.lacquerTheme, tasks = c.todayTasks;
    return _Programme(
      title: w.todaysPlan,
      facts: tasks.isEmpty
          ? null
          : w.progress(tasks.where((t) => t.done).length, tasks.length),
      children: [
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              w.noTasksToday,
              textAlign: TextAlign.center,
              style: t.textTheme.body,
            ),
          )
        else ...[
          // Tab walks the whole list before what is under it.
          FocusTraversalGroup(
            child: RawReorderableList<Task>(
              items: tasks,
              shrinkWrap: true,
              labelOf: (task) => w.text(task.title),
              onReorder: c.movePlan,
              proxyDecorator: (line, _, lift) =>
                  _LiftedLine(lift: lift, child: line),
              itemBuilder: (_, task, place) =>
                  _PlanLine(task, grip: _Grip(place)),
            ),
          ),
          const SizedBox(height: 8),
          const _Seam(strong: true),
          const SizedBox(height: 10),
          Padding(
            // Under the figures it adds up.
            padding: const EdgeInsetsDirectional.only(
              end: _Grip.width + LacquerSpacing.medium,
            ),
            child: _Leading(
              w.total,
              w.duration(tasks.fold(0, (sum, task) => sum + task.estimate)),
              strong: true,
            ),
          ),
        ],
      ],
    );
  }
}

class _PlanLine extends StatelessWidget {
  const _PlanLine(this.task, {required this.grip});

  final Task task;

  /// What it is carried by, at its end.
  final Widget grip;

  @override
  Widget build(BuildContext context) {
    final t = context.lacquerTheme, c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    final title = w.text(task.title), project = c.projectName(task.project);
    return StintRow(
      reach: const EdgeInsets.symmetric(horizontal: _Line.reach),
      control: grip,
      row: RawButton(
        key: ValueKey('plan-${task.id}'),
        onPressed: () => c.changeTasks([task.id], done: !task.done),
        role: RawButtonRole.checkbox,
        checked: task.done,
        excludeSemantics: true,
        semanticLabel: [
          title,
          project,
          if (running) w.runningTimer,
          w.duration(task.estimate),
        ].join(w.listSeparator),
        builder: (context, states, _) => _RowFace(
          states,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _Line.reach,
              vertical: 9,
            ),
            child: Row(
              spacing: LacquerSpacing.medium,
              children: [
                SizedBox(
                  width: _markWidth,
                  child: Center(
                    child: LacquerCheckIndicator(
                      states: {...states, if (task.done) WidgetState.selected},
                      value: task.done,
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Leading(
                        title,
                        w.duration(task.estimate),
                        style: _name(t).copyWith(
                          color: task.done ? t.colors.textMuted : null,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: t.colors.metal,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 7,
                        children: [
                          if (running)
                            LacquerLozenge(size: 9, color: t.colors.seal),
                          Flexible(
                            child: Text(
                              [
                                project,
                                if (running) w.runningTimer,
                              ].join(w.dot),
                              style: t.textTheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const StintRowSpace(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// What a line is carried by.
class _Grip extends StatelessWidget {
  const _Grip(this.place);

  final RawReorderItemDetails place;

  static const width = 34.0;

  @override
  Widget build(BuildContext context) => place.buildHandle(
    (context, states, lines) => SizedBox(
      width: width,
      height: 44,
      child: _RowFace(states, child: lines!),
    ),
    child: Icon(
      LucideIcons.gripVertical,
      size: 18,
      color: context.lacquerTheme.colors.textMuted,
    ),
  );
}

/// A line in the hand, on a plate of its own over the others.
class _LiftedLine extends StatelessWidget {
  const _LiftedLine({required this.lift, required this.child});

  final Animation<double> lift;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.lacquerTheme.colors;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -_Line.reach,
          right: -_Line.reach,
          top: 0,
          bottom: 0,
          child: FadeTransition(
            opacity: lift,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.raised,
                border: Border.all(color: c.metal),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF000000).withValues(alpha: .3),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
