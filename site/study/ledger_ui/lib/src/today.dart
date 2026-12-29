part of '../stint_ledger.dart';

extension _Today on _WorkspaceState {
  /// The day as a spread of the book: on the first page what was done today and
  /// what goes on, its hours adding up, and what is still planned; on the page
  /// that faces it the agents' entries, which wait for Maya's initials.
  Widget today() {
    final phone = context.isPhone;
    final date = [
      if (!phone) w.today,
      w.weekday(studyToday),
      w.shortDate(studyToday),
    ].join(w.dot);
    return _Page(
      title: w.greeting,
      facts: date,
      acts: [
        if (searchAct case final search?)
          KeyedSubtree(key: commandSpot, child: search),
        // A phone's bar has no place for New and for Settings.
        if (phone) ...[
          Builder(
            builder: (anchor) => _IconAct(
              icon: LucideIcons.plus,
              label: w.startNew,
              act: () => startNew(anchor),
            ),
          ),
          _IconAct(
            icon: LucideIcons.settings2,
            label: w.settings,
            act: () => go(Place.settings),
          ),
        ],
      ],
      body: WhenReady(
        this,
        builder: (context) => LayoutBuilder(
          builder: (context, box) {
            final t = context.ledgerTheme;
            final facing =
                box.maxWidth / MediaQuery.textScalerOf(context).scale(1) >=
                _Facing.least;
            // A phone's tour points at the first question: all of them together
            // are higher than the screen.
            final needs = _Hand(
              ink: _agentInk(t),
              asks: true,
              child: phone
                  ? NeedsYou(spot: needsSpot)
                  : KeyedSubtree(key: needsSpot, child: const NeedsYou()),
            );
            final day = KeyedSubtree(
              key: timerSpot,
              child: _Day(brief: phone),
            );
            final plan = KeyedSubtree(key: planSpot, child: const _Plan());
            Widget column(List<Widget> children) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: LedgerSpacing.s32,
              children: children,
            );
            if (facing) {
              return _Facing(
                column([day, plan]),
                column([needs, const AtWorkNow()]),
              );
            }
            return column([day, needs, plan, const AtWorkNow()]);
          },
        ),
      ),
    );
  }
}

/// What the day holds so far: the entry the timer writes, the ones that are done
/// under it, and what they come to. [brief] sets the done ones in one line.
class _Day extends StatelessWidget {
  const _Day({required this.brief});

  final bool brief;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    final entries = c.todayBlocks.reversed.toList();
    final done = entries.fold(0, (sum, e) => sum + e.end - e.start);
    return _HoursRules(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HoursHead(w.hoursSeries),
          const _Running(),
          if (!brief)
            for (final entry in entries) ...[const _Rule(), _EntryLine(entry)]
          else if (done > 0) ...[const _Rule(), _Earlier(done)],
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (context, now) => _Sum(
              w.today,
              done +
                  switch (c.data.timer) {
                    final timer? => now.data!.difference(timer.start).inMinutes,
                    null => 0,
                  },
            ),
          ),
        ],
      ),
    );
  }
}

/// The entries of the day that are done, in one line.
class _Earlier extends StatelessWidget {
  const _Earlier(this.minutes);

  final int minutes;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              context.words.earlierToday,
              style: context.kit.text(context).row,
            ),
          ),
          _HoursCell(minutes),
        ],
      ),
    ),
  );
}

/// An entry: what it was for, its project, and its hours in their column.
class _EntryLine extends StatelessWidget {
  const _EntryLine(this.entry, {this.times = false});

  final TimeEntry entry;

  /// Whether it says from when to when.
  final bool times;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, text = context.kit.text(context);
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: LedgerSpacing.s2,
                  children: [
                    Text(w.text(entry.note), style: text.row),
                    Facts([
                      if (times) w.timeRange(entry),
                      c.projectName(entry.project),
                    ]),
                  ],
                ),
              ),
            ),
            _HoursCell(entry.end - entry.start),
          ],
        ),
      ),
    );
  }
}

/// The entry that is still being written: what the timer runs on, how long, and
/// the two things to do with it. Stopped, the line stays, with the task it would
/// start.
class _Running extends StatelessWidget {
  const _Running();

  @override
  Widget build(BuildContext context) {
    final host = context.host, c = context.crew.c, w = c.words;
    final t = context.ledgerTheme, text = context.kit.text(context);
    final running = c.data.timer;
    final (:task, :choices, :next) = host.timer;
    final active = running != null && task != null;
    final shown = active ? task : next;

    void pick() => LedgerCommandPalette.show(
      context,
      hint: w.switchTask,
      commands: [
        for (final task in choices)
          LedgerCommand(
            label: w.text(task.title),
            group: c.projectName(task.project),
            onPressed: () => active ? c.track(task.id) : host.queue(task.id),
          ),
      ],
    );

    Widget reading(DateTime now) {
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
            style: t.figureMedium.copyWith(
              fontSize: 60,
              height: 1,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: active ? t.textPrimary : t.textTertiary,
            ),
          ),
        ),
      );
    }

    final clock = running == null
        ? reading(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, now) => reading(now.data!),
          );
    Widget minutely(Widget Function(DateTime now) build) =>
        StreamBuilder<DateTime>(
          stream: c.ticks(const Duration(minutes: 1)),
          initialData: c.repository.now(),
          builder: (_, now) => build(now.data!),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shown == null ? w.noTimerTasks : w.text(shown.title),
                    style: text.title,
                  ),
                  const SizedBox(height: 2),
                  minutely(
                    (now) => Facts([
                      if (shown != null) c.projectName(shown.project),
                      if (!active)
                        w.stoppedTimer
                      else if (c.estimateAt(now) case final spent?)
                        w.spentOfEstimate(spent.spent, spent.estimate),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  clock,
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: LedgerSpacing.s8,
                    runSpacing: LedgerSpacing.s8,
                    children: [
                      LedgerButton.ink(
                        Text(active ? w.stopTimer : w.startTimer),
                        icon: Icon(
                          active ? LucideIcons.square : LucideIcons.play,
                        ),
                        size: LedgerButtonSize.medium,
                        onPressed: active
                            ? c.stopTimer
                            : next == null
                            ? null
                            : () => c.track(next.id),
                      ),
                      LedgerButton(
                        Text(w.switchTask),
                        size: LedgerButtonSize.medium,
                        onPressed: choices.isEmpty ? null : pick,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: minutely(
              (now) => _HoursCell(
                active ? now.difference(running.start).inMinutes : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What is still to be entered, in Maya's order, with the hours it is reckoned at
/// in pencil: a press checks a line off; its grip moves it, or a long press
/// anywhere on it, or Alt and an arrow.
class _Plan extends StatelessWidget {
  const _Plan();

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words, tasks = c.todayTasks;
    if (tasks.isEmpty) {
      return LedgerSection(
        head: LedgerHead(Text(w.todaysPlan)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: LedgerSpacing.s12),
          child: Text(w.noTasksToday, style: context.ledgerTheme.body),
        ),
      );
    }
    return _HoursRules(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HoursHead(
            w.todaysPlan,
            note: w.progress(tasks.where((t) => t.done).length, tasks.length),
          ),
          // Tab walks the whole list before what is under it.
          FocusTraversalGroup(
            child: StintGripList(
              builder: (row) => LedgerReorderableList<Task>(
                items: tasks,
                labelOf: (task) => w.text(task.title),
                onReorder: c.movePlan,
                // Each line pads itself, inside its fill.
                style: const LedgerStyle(
                  padding: WidgetStatePropertyAll(EdgeInsets.zero),
                ),
                itemBuilder: (_, task) =>
                    row((grip) => _PlanLine(task, grip: grip)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanLine extends StatelessWidget {
  const _PlanLine(this.task, {required this.grip});

  static const _ring = 22.0;

  final Task task;

  /// How wide the grip beside it is.
  final double grip;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme, c = context.crew.c, w = c.words;
    final running = c.data.timer?.taskId == task.id;
    final title = w.text(task.title), project = c.projectName(task.project);
    return StintRow(
      reach: EdgeInsetsDirectional.only(
        start: _Line.reach,
        top: 1,
        end: _Line.reach + grip,
      ),
      row: LedgerPressable(
        key: ValueKey('plan-${task.id}'),
        onTap: () => c.changeTasks([task.id], done: !task.done),
        checked: task.done,
        semanticLabel: [
          title,
          project,
          if (running) w.runningTimer,
          w.duration(task.estimate),
        ].join(w.listSeparator),
        borderRadius: _Line.cornersOf(t),
        ringInsets: _Line.focusRoom,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: _Line.reach,
            vertical: 12,
          ),
          child: Row(
            children: [
              // Under faces its ring has their middle; in a column of its own it
              // begins on the edge.
              SizedBox(
                width: _Facing.roomIn(context) ? _ring : _faceWidth,
                child: Center(
                  child: LedgerCheck(value: task.done, size: _ring),
                ),
              ),
              const SizedBox(width: LedgerSpacing.s12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: LedgerSpacing.s2,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: LedgerMotion.of(context).baseDuration,
                        style: t.rowTitle.copyWith(
                          color: task.done ? t.textSecondary : t.textPrimary,
                          decoration: task.done
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          decorationColor: t.textSecondary,
                        ),
                        child: Text(title),
                      ),
                      Facts([project, if (running) w.runningTimer]),
                    ],
                  ),
                ),
              ),
              _HoursCell(
                task.estimate,
                style: TextStyle(
                  color: t.textTertiary,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
