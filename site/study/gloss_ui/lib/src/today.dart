part of '../stint_gloss.dart';

extension _Today on _WorkspaceState {
  /// The task that runs, what waits for Maya under it, and beside them the day's
  /// plan and everybody at work.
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
        if (phone)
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
            final needs = _OnPage(
              child: phone
                  ? NeedsYou(spot: needsSpot)
                  : KeyedSubtree(key: needsSpot, child: const NeedsYou()),
            );
            final timer = KeyedSubtree(
              key: timerSpot,
              child: const _RunningTask(),
            );
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: GlossSpacing.regular,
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

/// Today's plan in Maya's order, added up at the foot. A press ticks a task off;
/// its grip moves it, or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final t = context.glossTheme, tasks = c.todayTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Head(
          w.todaysPlan,
          trailing: tasks.isEmpty
              ? null
              : Text(
                  w.progress(tasks.where((t) => t.done).length, tasks.length),
                ),
        ),
        _Well(
          child: tasks.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(w.noTasksToday, style: t.textTheme.body),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                    const _Seam(),
                    Padding(
                      // Under the figures it adds up.
                      padding: const EdgeInsetsDirectional.only(
                        top: 12,
                        bottom: 11,
                        end: _Grip.width + GlossSpacing.medium,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              w.total,
                              style: _set(_name(t), FontWeight.w600),
                            ),
                          ),
                          Text(
                            w.duration(
                              tasks.fold(0, (sum, task) => sum + task.estimate),
                            ),
                            style: _figure(t, strong: true),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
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
    final t = context.glossTheme, c = context.crew.c, w = c.words;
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
              vertical: 10,
            ),
            child: Row(
              spacing: GlossSpacing.medium,
              children: [
                SizedBox(
                  width: _markWidth,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _Box(ticked: task.done, states: states),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: _name(t).copyWith(
                          color: task.done
                              ? t.colors.textSecondary
                              : running
                              ? t.colors.jadeText
                              : null,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        [project, if (running) w.runningTimer].join(w.dot),
                        style: t.textTheme.secondary,
                      ),
                    ],
                  ),
                ),
                Text(
                  w.duration(task.estimate),
                  style: _figure(
                    t,
                  ).copyWith(color: task.done ? t.colors.textSecondary : null),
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

/// A small pearl key that takes a tick.
class _Box extends StatelessWidget {
  const _Box({required this.ticked, this.states = const {}});

  final bool ticked;
  final Set<WidgetState> states;

  @override
  Widget build(BuildContext context) {
    final t = context.glossTheme, c = t.colors;
    // Rounder, the box would be a circle.
    final radius = math.min(5.0, t.corner(6));
    return SizedBox.square(
      dimension: 22,
      child: AnimatedGlossSurface(
        decoration:
            (ticked
                    ? GlossSurfaceDecoration.gel(c, radius: radius)
                    : GlossSurfaceDecoration.pearl(c, radius: radius))
                .copyWith(
                  lift: .4,
                  travel: states.contains(WidgetState.pressed) ? 1 : 0,
                ),
        child: ticked
            ? Icon(LucideIcons.check, size: 15, color: c.onJade)
            : null,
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
      color: context.glossTheme.colors.textSecondary,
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
    final c = context.glossTheme.colors;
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
            child: GlossSurface(
              decoration: GlossSurfaceDecoration.pearl(
                c,
                radius: context.glossTheme.corner(12),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
