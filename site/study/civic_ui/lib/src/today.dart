part of '../stint_civic.dart';

extension _Today on _WorkspaceState {
  /// What is asked of Maya, one question at a time, and beside it her timer
  /// and her plan.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      title: w.greeting,
      facts: [w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot),
      acts: beside
          ? const []
          : [
              if (searchAct case final search?)
                KeyedSubtree(key: commandSpot, child: search),
              _startNew,
              // A phone's row of places has none for Settings.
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
        builder: (context) {
          final questions = _Questions(spot: needsSpot);
          final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
          final plan = KeyedSubtree(key: planSpot, child: const _Plan());
          const now = AtWorkNow();
          return _Columns(
            [questions, now],
            [timer, plan],
            shares: (7, 5),
            narrow: [questions, timer, plan, now],
          );
        },
      ),
    );
  }
}

/// Maya's timer: what runs, for how long, and the ways to stop it or to go on
/// with another task.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final host = context.host, text = context.kit.text(context);
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showCivicCommandPalette(
      context: context.desk.context,
      labelText: w.switchTask,
      hintText: w.search,
      commands: [
        for (final task in choices)
          RawCommand(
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
            style: context.civicText.headingXL.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    }

    return _Section(
      active ? w.runningTimer : w.stoppedTimer,
      child: _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (running == null)
              clock(c.repository.now())
            else
              StreamBuilder<DateTime>(
                stream: c.ticks(const Duration(seconds: 1)),
                initialData: c.repository.now(),
                builder: (_, now) => clock(now.data!),
              ),
            const SizedBox(height: CivicSpacing.s8),
            if (shown == null)
              Text(w.noTimerTasks, style: text.quiet)
            else ...[
              Text(w.text(shown.title), style: text.name),
              const SizedBox(height: CivicSpacing.s4),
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
            const SizedBox(height: CivicSpacing.s16),
            StintPair(
              spacing: CivicSpacing.s12,
              first: CivicButton.secondary(
                expand: true,
                onPressed: active
                    ? c.stopTimer
                    : next == null
                    ? null
                    : () => c.track(next.id),
                child: Text(active ? w.stopTimer : w.startTimer),
              ),
              second: CivicButton.secondary(
                expand: true,
                onPressed: choices.isEmpty ? null : pick,
                child: Text(w.switchTask),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The day's plan in Maya's order. A press anywhere on a row ticks it; its grip
/// moves it, or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    final tasks = c.todayTasks;
    return _Section(
      w.todaysPlan,
      end: tasks.isEmpty
          ? null
          : Text(w.progress(tasks.where((t) => t.done).length, tasks.length)),
      child: tasks.isEmpty
          ? _Card(child: Text(w.noTasksToday, style: kit.text(context).quiet))
          : _Card(
              rows: true,
              // Tab walks the whole list before what is under it.
              child: FocusTraversalGroup(
                child: RawReorderableList<Task>(
                  items: tasks,
                  keyOf: (task) => task.id,
                  labelOf: (task) => w.text(task.title),
                  onReorder: c.movePlan,
                  shrinkWrap: true,
                  proxyDecorator: (child, _, _) => _Held(child: child),
                  itemBuilder: (context, task, place) => Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (place.index > 0) const _Rule(),
                      StintRow(
                        row: _PlanRow(task),
                        control: Padding(
                          padding: EdgeInsetsDirectional.only(
                            end: math.max(0, _inset(context) - 14),
                          ),
                          child: place.buildHandle(
                            (context, states, _) => MouseRegion(
                              cursor: SystemMouseCursors.grab,
                              child: SizedBox.square(
                                dimension: 40,
                                child: ColoredBox(
                                  color: states.contains(WidgetState.focused)
                                      ? context.civicTheme.focus
                                      : context.civicTheme.focus.withValues(
                                          alpha: 0,
                                        ),
                                  child: Icon(
                                    LucideIcons.gripVertical,
                                    size: 20,
                                    color: states.contains(WidgetState.focused)
                                        ? context.civicTheme.onFocus
                                        : context.civicTheme.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}

/// A row in the hand: a card of its own, edged in the colour of an action.
class _Held extends StatelessWidget {
  const _Held({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.background,
        shape: t.shapeScheme.corners
            .border(RawCorner.small)
            .copyWith(side: BorderSide(color: t.action, width: 3)),
      ),
      child: child,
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
    return _PressRow(
      key: ValueKey('plan-${task.id}'),
      checked: task.done,
      label: [
        w.text(task.title),
        c.projectName(task.project),
        if (running) w.runningTimer,
      ].join(w.listSeparator),
      onPressed: () => c.changeTasks([task.id], done: !task.done),
      padding: EdgeInsetsDirectional.only(
        start: _inset(context),
        top: CivicSpacing.s12,
        bottom: CivicSpacing.s12,
      ),
      child: Row(
        spacing: CivicSpacing.s12,
        children: [
          // It begins where a face does, and the words after it as after a face.
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 36),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 1,
              child: _Box(checked: task.done),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: CivicSpacing.s4,
              children: [
                Text(w.text(task.title), style: text.row),
                Text(
                  [
                    c.projectName(task.project),
                    if (running) w.runningTimer,
                  ].join(w.dot),
                  style: running && !task.done ? text.heading : text.quiet,
                ),
              ],
            ),
          ),
          const StintRowSpace(),
        ],
      ),
    );
  }
}

/// The box of a row that is ticked: the look's checkbox, which leaves the press
/// to the row.
class _Box extends StatelessWidget {
  const _Box({required this.checked});

  final bool checked;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeFocus(
      // It is as large as it is drawn: the row is what is pressed.
      child: CivicTheme(
        data: context.civicTheme.copyWith(
          tapTargets: const RawTapTargets(touch: Size.zero, pointer: Size.zero),
        ),
        child: CivicCheckbox(value: checked, onChanged: (_) {}),
      ),
    ),
  );
}
