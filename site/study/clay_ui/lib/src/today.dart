part of '../stint_clay.dart';

extension _Today on _WorkspaceState {
  /// The table this morning: what waits for Maya, piece by piece, and beside it
  /// her timer and her plan.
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
          // A phone's dock has no place for Settings.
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
        builder: (context) => _Loose(
          child: LayoutBuilder(
            builder: (context, box) {
              final wide =
                  box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
                  780;
              // Together the questions are higher than the window: the tour
              // points at the first.
              final needs = NeedsYou(spot: needsSpot);
              final timer = KeyedSubtree(key: timerSpot, child: const _Timer());
              final plan = KeyedSubtree(key: planSpot, child: const _Plan());
              Widget column(List<Widget> children) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ClaySpacing.extraLarge,
                children: children,
              );
              // Room for the shade over the timer, which reaches further the
              // higher the theme's clay stands.
              return Padding(
                padding: EdgeInsets.only(
                  top: math.max(
                    ClaySpacing.small,
                    ClaySpacing.regular *
                        (context.clayTheme.shapeScheme.depth ?? 1),
                  ),
                ),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: ClaySpacing.extraLarge,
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
                    : column([timer, needs, plan, const AtWorkNow()]),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Maya's timer: a lump of the accent's clay while it runs, with the time on
/// it. Stopped, it is pressed flat, and offers the task it would start.
class _Timer extends StatelessWidget {
  const _Timer();

  @override
  Widget build(BuildContext context) {
    final host = context.host, kit = context.kit, text = kit.text(context);
    final theme = context.clayTheme, colors = theme.colors;
    final c = context.crew.c, w = c.words, running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;
    final ink = active ? colors.onAccent : colors.text;
    final quiet = text.quiet.copyWith(
      color: active ? colors.onAccent : colors.textSecondary,
    );

    void pick() => showClayCommandPalette(
      context,
      hintText: w.search,
      commands: [
        for (final task in choices)
          ClayCommand(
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
              fontSize: 52,
              height: 1.1,
              color: active ? ink : colors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      );
    }

    final corner = theme.shapeScheme.corners.extraLarge;
    return AnimatedClaySurface(
      decoration: active
          ? ClaySurfaceDecoration.raised(
              colors,
              color: colors.accent,
              radius: corner,
            ).copyWith(elevation: 1.4)
          : _pressedFlat(colors, corner),
      child: Padding(
        padding: const EdgeInsets.all(ClaySpacing.large),
        child: LayoutBuilder(
          builder: (context, box) {
            final words = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(active ? w.runningTimer : w.stoppedTimer, style: quiet),
                if (running == null)
                  clock(c.repository.now())
                else
                  StreamBuilder<DateTime>(
                    stream: c.ticks(const Duration(seconds: 1)),
                    initialData: c.repository.now(),
                    builder: (_, now) => clock(now.data!),
                  ),
                const SizedBox(height: ClaySpacing.medium),
                if (shown == null)
                  Text(w.noTimerTasks, style: quiet)
                else ...[
                  Text(
                    w.text(shown.title),
                    style: theme.textTheme.title.copyWith(color: ink),
                  ),
                  const SizedBox(height: ClaySpacing.hairline),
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
                      style: quiet,
                    ),
                  ),
                ],
              ],
            );
            final turn = active
                ? ClayButton(
                    icon: const _StopSign(),
                    onPressed: c.stopTimer,
                    child: Text(w.stopTimer),
                  )
                : ClayButton.filled(
                    icon: const Icon(LucideIcons.play),
                    onPressed: next == null ? null : () => c.track(next.id),
                    child: Text(w.startTimer),
                  );
            final other = ClayButton(
              onPressed: choices.isEmpty ? null : pick,
              child: Text(w.switchTask),
            );
            if (box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
                560) {
              return Row(
                spacing: ClaySpacing.large,
                children: [
                  Expanded(child: words),
                  IntrinsicWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: ClaySpacing.medium,
                      children: [turn, other],
                    ),
                  ),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ClaySpacing.roomy,
              children: [
                words,
                StintPair(
                  spacing: ClaySpacing.medium,
                  first: turn,
                  second: other,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The day's plan in Maya's order, a piece for each task. A press presses it
/// flat, or lifts it again; its grip moves it, or a long press anywhere on it,
/// or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme, colors = theme.colors;
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ClaySpacing.medium,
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
              proxyDecorator: (child, _, animation) => ScaleTransition(
                scale: Tween(begin: 1.0, end: 1.03).animate(animation),
                child: child,
              ),
              itemBuilder: (context, task, place) => Padding(
                padding: EdgeInsets.only(
                  bottom: place.index == place.count - 1
                      ? 0
                      : ClaySpacing.small + 2,
                ),
                child: StintRow(
                  row: _PlanPiece(task),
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
                                : colors.textSecondary,
                          ),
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

/// One ring round it where the theme has an outline: the cup inside the mark
/// would have a second.
class _TickBox extends StatelessWidget {
  const _TickBox({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final theme = context.clayTheme;
    return ClayTheme(
      data: theme.copyWith(edge: BorderSide.none),
      child: ClayCheckMark(
        value: done,
        states: const {},
        style: RawStyleOf([
          ClayStyle(side: WidgetStatePropertyAll(theme.edge)),
        ], const {}),
      ),
    );
  }
}

class _PlanPiece extends StatelessWidget {
  const _PlanPiece(this.task);

  final Task task;

  @override
  Widget build(BuildContext context) {
    final colors = context.clayTheme.colors, text = context.kit.text(context);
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
      builder: (context, states, _) => _Piece(
        done: task.done,
        states: states,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 0, 10),
            child: Row(
              spacing: ClaySpacing.medium,
              children: [
                // The box stands where the marks over and under it do.
                SizedBox(
                  width: 36,
                  child: Center(
                    heightFactor: 1,
                    child: _TickBox(done: task.done),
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
                          color: task.done ? colors.textSecondary : null,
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

/// Stop, as on every player: a square, filled.
class _StopSign extends StatelessWidget {
  const _StopSign();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 13,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: IconTheme.of(context).color,
        borderRadius: BorderRadius.circular(3),
      ),
    ),
  );
}
