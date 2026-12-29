part of '../stint_keycap.dart';

extension _Today on _WorkspaceState {
  /// What waits for Maya, the first of it with its keys lit, and beside it her
  /// timer and her plan.
  Widget today() {
    final phone = context.isPhone;
    return _Page(
      topBar: _barOf(
        context,
        title: w.greeting,
        facts: [w.weekday(studyToday), w.shortDate(studyToday)].join(w.dot),
        acts: [
          if (searchAct case final search?)
            KeyedSubtree(key: commandSpot, child: search),
          if (phone) _startNew,
          // A phone's row of keys has no place for Settings.
          if (phone)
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
            final timer = KeyedSubtree(
              key: timerSpot,
              child: _Timer(titled: wide),
            );
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: KeycapSpacing.extraLarge,
              children: children,
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: KeycapSpacing.extraLarge,
                    children: [
                      Expanded(
                        flex: 7,
                        child: PagePart(
                          child: column([needs, const AtWorkNow()]),
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: PagePart(child: column([timer, plan])),
                      ),
                    ],
                  )
                : column([timer, needs, plan, const AtWorkNow()]);
          },
        ),
      ),
    );
  }
}

/// Maya's timer: a small display, which tells whether the time runs, and under it
/// the key that stops or starts it and the one for another task.
class _Timer extends StatelessWidget {
  const _Timer({this.titled = false});

  /// Whether its name stands over it, as the names of the lists beside it do.
  final bool titled;

  @override
  Widget build(BuildContext context) {
    final host = context.host, text = context.kit.text(context);
    final theme = context.keycapTheme, colors = theme.colors;
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => showKeycapCommandPalette(
      context: context,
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
            style: theme.textTheme.display.copyWith(
              fontSize: 44,
              height: 52 / 44,
              color: active ? colors.text : colors.textMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    }

    final name = active ? w.runningTimer : w.stoppedTimer;
    final display = KeycapWell(
      child: Padding(
        padding: const EdgeInsets.all(KeycapSpacing.regular),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!titled) Text(name, style: text.quiet),
            if (running == null)
              clock(c.repository.now())
            else
              StreamBuilder<DateTime>(
                stream: c.ticks(const Duration(seconds: 1)),
                initialData: c.repository.now(),
                builder: (_, now) => clock(now.data!),
              ),
            const SizedBox(height: KeycapSpacing.small),
            if (shown == null)
              Text(w.noTimerTasks, style: text.quiet)
            else ...[
              Text(w.text(shown.title), style: text.name),
              const SizedBox(height: KeycapSpacing.hairline),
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
          ],
        ),
      ),
    );
    final full = KeycapButton.styleFrom(strength: KeycapStrength.full);
    final turn = KeycapButton(
      style: full,
      onPressed: active
          ? c.stopTimer
          : next == null
          ? null
          : () => c.track(next.id),
      icon: active ? const _StopSign() : const Icon(LucideIcons.play, size: 17),
      child: Text(active ? w.stopTimer : w.startTimer),
    );
    final other = KeycapButton.modifier(
      style: full,
      onPressed: choices.isEmpty ? null : pick,
      child: Text(w.switchTask),
    );
    final timer = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.small,
      children: [
        display,
        StintPair(first: turn, second: other),
      ],
    );
    return titled
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: KeycapSpacing.medium,
            children: [_Heading(name), timer],
          )
        : timer;
  }
}

/// Stop, as on every player: a square, filled.
class _StopSign extends StatelessWidget {
  const _StopSign();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 12,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: IconTheme.of(context).color,
        borderRadius: BorderRadius.circular(2.5),
      ),
    ),
  );
}

/// The day's plan in Maya's order, each task with a small key that stays down
/// once it is done. A press anywhere on a row presses its key; its grip moves
/// it, or a long press anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final colors = context.keycapTheme.colors;
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: KeycapSpacing.medium,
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
            child: KeycapWell(
              page: true,
              child: RawReorderableList<Task>(
                items: tasks,
                keyOf: (task) => task.id,
                labelOf: (task) => w.text(task.title),
                onReorder: c.movePlan,
                shrinkWrap: true,
                proxyDecorator: (child, _, _) => KeycapPanel(
                  radius: BorderRadius.circular(
                    context.keycapTheme.radius(RawCorner.small),
                  ),
                  child: child,
                ),
                itemBuilder: (context, task, place) => Stack(
                  children: [
                    StintRow(
                      row: _PlanRow(task),
                      control: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: place.buildHandle(
                          (context, states, _) => MouseRegion(
                            cursor: SystemMouseCursors.grab,
                            child: SizedBox.square(
                              dimension: 40,
                              child: Icon(
                                LucideIcons.gripVertical,
                                size: 18,
                                color: states.contains(WidgetState.focused)
                                    ? colors.accentText
                                    : colors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (place.index > 0)
                      const PositionedDirectional(
                        top: 0,
                        start: 52,
                        end: KeycapSpacing.regular,
                        child: KeycapDivider(),
                      ),
                  ],
                ),
              ),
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
    final theme = context.keycapTheme, colors = theme.colors;
    final text = context.kit.text(context);
    final c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    return RawButton(
      key: ValueKey('plan-${task.id}'),
      onPressed: () => c.changeTasks([task.id], done: !task.done),
      checked: task.done,
      semanticLabel: [
        w.text(task.title),
        c.projectName(task.project),
        if (running) w.runningTimer,
      ].join(w.listSeparator),
      excludeSemantics: true,
      builder: (context, states, _) => KeycapLit(
        lit: states.contains(WidgetState.focused),
        light: KeycapLight.floor,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 9, 0, 9),
            child: Row(
              spacing: 14,
              children: [
                // The box stands where the marks over and under it do.
                SizedBox(
                  width: 36,
                  child: Center(
                    heightFactor: 1,
                    child: KeycapToggleKey(
                      theme: theme,
                      states: states.difference({WidgetState.focused}),
                      latched: task.done,
                      shape: KeycapToggleShape.square,
                      legend: (color, t) => Opacity(
                        opacity: t,
                        child: Icon(LucideIcons.check, size: 15, color: color),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        w.text(task.title),
                        style: text.row.copyWith(
                          color: task.done ? colors.textMuted : null,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      Text(
                        [
                          c.projectName(task.project),
                          if (running) w.runningTimer,
                        ].join(w.dot),
                        style: running && !task.done
                            ? text.quiet.copyWith(color: colors.accentText)
                            : text.quiet,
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
