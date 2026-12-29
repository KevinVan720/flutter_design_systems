part of '../stint_appliance.dart';

extension _Today on _WorkspaceState {
  /// What runs on the display, what waits for Maya over its keys, and the day's
  /// plan on the slip that comes out beside them.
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
        // A phone's row of keys has no place for Settings.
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
            final needs = _OnHousing(
              child: phone
                  ? NeedsYou(spot: needsSpot)
                  : KeyedSubtree(key: needsSpot, child: const NeedsYou()),
            );
            final timer = KeyedSubtree(
              key: timerSpot,
              child: const _RunningTask(),
            );
            final plan = KeyedSubtree(key: planSpot, child: const _PlanSlip());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ApplianceSpacing.large,
              children: children,
            );
            return facing
                ? kit.beside(
                    column([timer, needs]),
                    column([plan, const _AtWorkDisplay()]),
                    shares: (6, 5),
                  )
                : column([timer, needs, plan, const _AtWorkDisplay()]);
          },
        ),
      ),
    );
  }
}

/// Today's plan on paper, in Maya's order, added up at the foot. A press ticks a
/// task off; its grip moves it, or a long press anywhere on it, or Alt and an
/// arrow.
class _PlanSlip extends StatelessWidget {
  const _PlanSlip();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final t = context.applianceTheme, tasks = c.todayTasks;
    return _Slip(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SlipHead(
            w.todaysPlan,
            facts: tasks.isEmpty
                ? null
                : w.progress(tasks.where((t) => t.done).length, tasks.length),
          ),
          const _Dashes(),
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
            const SizedBox(height: 4),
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
            const SizedBox(height: 6),
            const _Dashes(twice: true),
            const SizedBox(height: 10),
            Padding(
              // Under the figures it adds up.
              padding: const EdgeInsetsDirectional.only(
                end: _Grip.width + ApplianceSpacing.medium,
              ),
              child: _SlipLine(
                Text(
                  w.total,
                  style: t.textTheme.label.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                w.duration(tasks.fold(0, (sum, task) => sum + task.estimate)),
                strong: true,
              ),
            ),
          ],
        ],
      ),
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
    final t = context.applianceTheme, c = context.crew.c, w = c.words;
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
        builder: (context, states, _) => AnimatedApplianceSurface(
          decoration: _slot(t, states, radius: t.radiusSmallKey),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: _Line.reach,
              vertical: 9,
            ),
            child: Row(
              spacing: ApplianceSpacing.medium,
              children: [
                SizedBox(
                  width: _markWidth,
                  child: Center(child: _Box(ticked: task.done)),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: t.textTheme.label.copyWith(
                          color: task.done ? t.colors.textMuted : t.colors.text,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (running)
                        _LampLine(
                          [project, w.runningTimer].join(w.dot),
                          style: t.textTheme.secondary,
                        )
                      else
                        Text(project, style: t.textTheme.secondary),
                    ],
                  ),
                ),
                Text(
                  w.duration(task.estimate),
                  style: _SlipLine.figures(t)
                      .copyWith(color: task.done ? t.colors.textMuted : null),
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

/// A box printed on the slip, and the tick a hand put in it.
class _Box extends StatelessWidget {
  const _Box({required this.ticked});

  final bool ticked;

  @override
  Widget build(BuildContext context) {
    final c = context.applianceTheme.colors;
    return SizedBox.square(
      dimension: 20,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(
                  color: ticked ? c.textMuted : c.text,
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(
                  cornerWith(context.applianceTheme.shapeScheme.corners, 3),
                ),
              ),
            ),
          ),
          Positioned(
            left: 1,
            top: -5,
            child: AnimatedScale(
              scale: ticked ? 1 : 0,
              duration: rawReduceMotionOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 140),
              curve: Curves.easeOutBack,
              child: Icon(LucideIcons.check, size: 24, color: c.signalText),
            ),
          ),
        ],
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
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
    return place.buildHandle(
      (context, states, lines) => SizedBox(
        width: width,
        height: 44,
        child: AnimatedApplianceSurface(
          decoration: _slot(t, states, radius: t.radiusSmallKey),
          child: lines!,
        ),
      ),
      child: Icon(
        LucideIcons.gripVertical,
        size: 18,
        color: t.colors.textMuted,
      ),
    );
  }
}

/// A line in the hand: a strip of the paper, over the others.
class _LiftedLine extends StatelessWidget {
  const _LiftedLine({required this.lift, required this.child});

  final Animation<double> lift;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.applianceTheme;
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
                color: _Slip.of(t),
                borderRadius: BorderRadius.circular(t.radiusSmallKey),
                boxShadow: [
                  BoxShadow(
                    color: t.colors.shade.withValues(alpha: .3),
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
