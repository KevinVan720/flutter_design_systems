part of '../stint_nothing.dart';

extension _Today on _WorkspaceState {
  Widget today() => screen(
    w.greeting,
    actions: [
      // A phone's bar has no place for Settings.
      if (_addOnPage == null)
        NothingIconButton(
          icon: const NothingIcon(NothingIcons.settings),
          semanticLabel: w.settings,
          onPressed: () => go(Place.settings),
        ),
      KeyedSubtree(key: commandSpot, child: command),
      ?_addOnPage,
    ],
    (width) => dataBody(() => _todayBody(width)),
  );

  // A phone has it beside its bar.
  Widget? get _addOnPage => bar
      ? null
      : NothingIconButton.primary(
          icon: const NothingIcon(NothingIcons.add),
          semanticLabel: w.newTask,
          onPressed: create,
        );

  Widget _todayBody(double width) {
    final timer = KeyedSubtree(key: timerSpot, child: _timerCard(width));
    final plan = KeyedSubtree(key: planSpot, child: _plan());
    final people = _people();
    final week = KeyedSubtree(key: weekSpot, child: _week());
    final blocks = _blocks(), later = _later(), feed = _feed();
    Widget stack(List<Widget> sections) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: sections,
    );
    if (width < 620 * em) {
      return stack([
        timer,
        _widgets(2),
        plan,
        week,
        people,
        blocks,
        later,
        feed,
      ]);
    }
    return stack([
      timer,
      _widgets(4),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Expanded(flex: 7, child: stack([plan, week, blocks])),
          Expanded(flex: 6, child: stack([people, later, feed])),
        ],
      ),
    ]);
  }

  /// The day in figures: squares and rounds, [across] of them in a row.
  Widget _widgets(int across) {
    final type = theme.textTheme;
    final monday = mondayOf(studyToday);
    final today = c.dailyMinutes(monday)[studyToday.weekday - 1];
    final week = c.totalMinutes(monday), target = c.settings.weekTarget;
    final open = c.openTasks.length;
    // Large words have no room in a square: those two are as wide as the page.
    final full = across == 2 && large;
    final squares = [
      _Widget(
        wide: full,
        onTap: () => go(Place.time),
        over: w.today,
        middle: Text(
          '${w.number(today ~/ 60)}:'
          '${w.number(today % 60).padLeft(2, w.number(0))}',
          textDirection: TextDirection.ltr,
          semanticsLabel: w.duration(today),
          style: type.figure,
        ),
        under: NothingProgressBar(
          value: math.min(1, today / math.max(1, target / 5)),
          semanticLabel: w.ofTarget(today, target ~/ 5),
        ),
      ),
      _Widget(
        wide: full,
        onTap: () => go(Place.time),
        over: w.week,
        middle: Text(
          w.duration(week),
          style: NothingTextTheme.sized(type.display, 34),
        ),
        under: Text(w.toTarget(week, target), style: type.secondary),
      ),
      _Widget.round(
        over: w.weekdayShort(studyToday),
        middle: Text(
          w.number(studyToday.day),
          style: NothingTextTheme.sized(type.figure, 60),
        ),
      ),
      _Widget.round(
        onTap: () => go(Place.tasks),
        over: w.openTasks,
        middle: Text(
          w.number(open),
          style: NothingTextTheme.sized(type.figure, 60),
        ),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (full) ...squares.take(2),
        for (var i = full ? 2 : 0; i < squares.length; i += across)
          Row(
            spacing: 12,
            children: [
              for (final square in squares.skip(i).take(across))
                Expanded(child: square),
            ],
          ),
      ],
    );
  }

  Widget _timerCard(double width) {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;
    final wide = width >= 620 * em;
    final size = wide
        ? 276.0
        : math.min(332.0, math.max(200.0, width - 2 * 24));

    Widget dial(DateTime now) {
      final past = timer == null ? Duration.zero : now.difference(timer.start);
      final value = w.elapsed(past);
      return NothingGauge.dial(
        value: past.inSeconds / 60 % 60,
        max: 60,
        size: size,
        semanticLabel: w.runningTimer,
        semanticValue: w.elapsedLabel(value),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            Semantics(
              identifier: 'stint-elapsed',
              label: w.elapsedLabel(value),
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  key: const ValueKey('today-timer-digits'),
                  // The digits read left to right in every language.
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  style: NothingTextTheme.sized(
                    type.clock,
                    size * 0.12,
                  ).copyWith(color: active ? null : colors.inkFaint),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Another task, from a menu of the open ones.
    Widget pick({required bool main}) => NothingMenu(
      semanticLabel: active ? w.switchTask : w.startTimer,
      entries: [
        for (final item in choices.take(8))
          NothingMenuEntry(
            label: w.text(item.title),
            onPressed: () => c.track(item.id),
          ),
      ],
      builder: (context, anchor) => main
          ? NothingButton.primary(
              key: const ValueKey('today-action-first'),
              wide: true,
              icon: const NothingIcon(NothingIcons.play),
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.startTimer),
            )
          : NothingButton(
              key: const ValueKey('today-action-last'),
              wide: true,
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.switchTask),
            ),
    );

    final spent = StreamBuilder<DateTime>(
      stream: c.ticks(const Duration(minutes: 1)),
      initialData: c.repository.now(),
      builder: (_, time) {
        final now = active ? c.estimateAt(time.data!) : null;
        if (now == null) return const SizedBox.shrink();
        return Text(
          w.spentOfEstimate(now.spent, now.estimate),
          textAlign: wide ? null : TextAlign.center,
          style: type.secondary.copyWith(
            color: now.spent > now.estimate ? colors.danger : null,
          ),
        );
      },
    );
    final words = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          active ? w.text(task.title) : w.noTimerTasks,
          textAlign: wide ? null : TextAlign.center,
          style: wide ? type.headline : type.title,
        ),
        if (active) ...[const SizedBox(height: 4), spent],
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 328),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (active) ...[
                NothingButton.primary(
                  key: const ValueKey('today-action-first'),
                  wide: true,
                  icon: const NothingIcon(NothingIcons.stop),
                  onPressed: c.stopTimer,
                  child: Text(w.stopTimer),
                ),
                pick(main: false),
              ] else
                pick(main: true),
            ],
          ),
        ),
      ],
    );
    final ring = timer == null
        ? dial(c.repository.now())
        : StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(seconds: 1)),
            initialData: c.repository.now(),
            builder: (_, time) => dial(time.data!),
          );
    return NothingCard(
      key: const ValueKey('today-timer'),
      style: NothingStyle(
        padding: WidgetStatePropertyAll(
          wide
              ? const EdgeInsets.fromLTRB(24, 36, 24, 24)
              : const EdgeInsets.fromLTRB(16, 18, 16, 16),
        ),
      ),
      child: wide
          ? Row(
              spacing: 40,
              children: [
                ring,
                Expanded(child: words),
              ],
            )
          : Column(
              children: [
                if (active) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Flexible(
                        child: Text(
                          c.projectName(task.project),
                          style: type.caps.copyWith(fontSize: 13),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          w.since(timer.start),
                          textAlign: TextAlign.end,
                          style: type.caps.copyWith(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                ring,
                const SizedBox(height: 18),
                words,
              ],
            ),
    );
  }

  Widget _plan() {
    final tasks = c.todayTasks;
    return _Section(
      key: const ValueKey('today-plan-face'),
      title: w.todaysPlan,
      aside: tasks.isEmpty
          ? null
          : w.progress(tasks.where((t) => t.done).length, tasks.length),
      rows: [
        if (tasks.isEmpty) NothingListTile(title: Text(w.noTasksToday)),
        for (final task in tasks) _planRow(task),
        NothingListTile(
          leading: const _Lead(child: NothingIcon(NothingIcons.forward)),
          title: Text(w.viewTasks),
          trailing: Text(w.number(c.openTasks.length)),
          onTap: () => go(Place.tasks),
        ),
      ],
    );
  }

  Widget _planRow(Task task) => MergeSemantics(
    key: ValueKey('plan-${task.id}'),
    child: Semantics(
      checked: task.done,
      child: NothingListTile(
        leading: _Lead(
          key: ValueKey('today-plan-lead-${task.id}'),
          child: _RowBox(on: task.done),
        ),
        title: Text(
          w.text(task.title),
          style: task.done
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: theme.colors.inkFaint,
                )
              : null,
        ),
        subtitle: Text.rich(
          TextSpan(
            text: c.projectName(task.project),
            children: [
              if (c.data.timer?.taskId == task.id)
                TextSpan(
                  text: '${w.dot}${w.runningTimer}',
                  style: TextStyle(color: theme.colors.ink),
                ),
            ],
          ),
        ),
        trailing: Text(w.duration(task.estimate)),
        onTap: () => c.changeTasks([task.id], done: !task.done),
      ),
    ),
  );

  Widget _week() {
    final monday = mondayOf(studyToday);
    return _Section(
      key: const ValueKey('today-chart'),
      title: w.hoursThisWeek,
      aside: w.duration(c.totalMinutes(monday)),
      child: _WeekChart(words: w, daily: c.dailyMinutes(monday), week: monday),
    );
  }

  Widget _people() => _Section(
    key: const ValueKey('today-team'),
    title: w.teamActivity,
    rows: [
      for (final p in team)
        NothingListTile(
          leading: NothingAvatar(
            key: ValueKey('today-team-lead-${p.id}'),
            initials: _initials(w.text(p.name)),
            active: p.id == 'maya' && c.data.timer != null,
          ),
          title: Text(w.text(p.name)),
          subtitle: Text(switch (c.currentTask(p.id)) {
            final task? => w.text(task.title),
            null => w.notTracking,
          }),
        ),
    ],
  );

  Widget _blocks() {
    final entries = c.todayBlocks;
    return _Section(
      key: const ValueKey('today-blocks'),
      title: w.timeBlocks,
      rows: [
        if (entries.isEmpty) NothingListTile(title: Text(w.noBlocks)),
        for (final entry in entries)
          NothingListTile(
            title: Text(w.text(entry.note)),
            subtitle: Text(c.projectName(entry.project)),
            trailing: Text(w.timeRange(entry)),
          ),
      ],
    );
  }

  Widget _later() {
    final upcoming = c.laterThisWeek;
    return _Section(
      key: const ValueKey('today-later'),
      title: w.laterThisWeek,
      rows: [
        if (upcoming.isEmpty) NothingListTile(title: Text(w.allClear)),
        for (final t in upcoming)
          NothingListTile(
            title: Text(w.text(t.title)),
            subtitle: Text(c.projectName(t.project)),
            trailing: Text(w.weekday(t.due)),
            onTap: () => open(t),
          ),
      ],
    );
  }

  Widget _feed() => StreamBuilder<DateTime>(
    stream: c.ticks(const Duration(minutes: 1)),
    initialData: c.repository.now(),
    builder: (_, time) => _Section(
      key: const ValueKey('today-feed'),
      title: w.recentActivity,
      rows: [
        if (c.data.activity.isEmpty) NothingListTile(title: Text(w.noActivity)),
        for (final event in c.data.activity.take(5))
          NothingListTile(
            title: Text(w.eventAction(event, c.personName(event.person))),
            subtitle: Text(w.text(event.subject)),
            trailing: Text(w.timeAgo(event.at, time.data!)),
          ),
      ],
    ),
  );
}

// What leads a row, in one width so that the titles share an edge.
class _Lead extends StatelessWidget {
  const _Lead({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 24,
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}

// A row's box: it shows what the row's own press sets.
class _RowBox extends StatelessWidget {
  const _RowBox({required this.on});
  final bool on;
  @override
  Widget build(BuildContext context) => _Shown(
    child: NothingCheckbox(value: on, onChanged: (_) {}),
  );
}

// A control that only shows a state its row sets: no press, no focus, no room
// of its own round it.
class _Shown extends StatelessWidget {
  const _Shown({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ExcludeFocus(
      child: IgnorePointer(
        child: RawTapTargetScope(
          targets: const RawTapTargets(touch: Size.zero, pointer: Size.zero),
          child: child,
        ),
      ),
    ),
  );
}

// A square of the day: a name over a figure and a line under it. A round one
// has only the two.
class _Widget extends StatelessWidget {
  const _Widget({
    required this.over,
    required this.middle,
    required Widget this.under,
    this.wide = false,
    this.onTap,
  });
  const _Widget.round({required this.over, required this.middle, this.onTap})
    : under = null,
      wide = false;

  final String over;
  final Widget middle;
  final Widget? under;

  /// As wide as the page and as high as its words, for large ones.
  final bool wide;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final type = theme.textTheme;
    final name = Text(
      upperCaseFor(over, Localizations.maybeLocaleOf(context)),
      semanticsLabel: over,
      maxLines: 2,
      textAlign: under == null ? TextAlign.center : null,
      textWidthBasis: TextWidthBasis.longestLine,
      style: type.caps,
    );
    final foot = under;
    if (foot != null && wide) {
      return NothingCard(
        onTap: onTap,
        style: NothingStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.all(20)),
          borderRadius: WidgetStatePropertyAll(
            BorderRadius.circular(theme.corners.dialog),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            name,
            FittedBox(fit: BoxFit.scaleDown, child: middle),
            foot,
          ],
        ),
      );
    }
    return AspectRatio(
      aspectRatio: 1,
      child: NothingCard(
        onTap: onTap,
        style: NothingStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.all(16)),
          borderRadius: WidgetStatePropertyAll(
            BorderRadius.circular(foot == null ? 999 : theme.corners.dialog),
          ),
        ),
        child: foot == null
            ? Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 10,
                    children: [
                      // Inside the circle's curve.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: math.max(
                            130,
                            MediaQuery.textScalerOf(context).scale(86),
                          ),
                        ),
                        child: name,
                      ),
                      middle,
                      const SizedBox(height: 14),
                    ],
                  ),
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  name,
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(fit: BoxFit.scaleDown, child: middle),
                    ),
                  ),
                  foot,
                ],
              ),
      ),
    );
  }
}

// A week in seven columns of dots, one for each hour.
class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.words,
    required this.daily,
    required this.week,
  });
  final StintWords words;

  /// Its Monday.
  final DateTime week;
  final List<int> daily;

  @override
  Widget build(BuildContext context) {
    final theme = NothingTheme.of(context);
    final c = theme.colors;
    final hours = math.max(10, (daily.fold(0, math.max) / 60).ceil());
    return Row(
      children: [
        for (final (i, minutes) in daily.indexed)
          Expanded(
            child: Semantics(
              label:
                  '${words.weekday(addDays(week, i))}, ${words.duration(minutes)}',
              excludeSemantics: true,
              child: Column(
                children: [
                  CustomPaint(
                    size: Size(8, hours * 16 - 8),
                    painter: _Hours(
                      minutes / 60,
                      of: hours,
                      on: c.ink,
                      off: c.dotOff,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    words.weekdayNarrow(addDays(week, i)),
                    key: ValueKey('today-day-label-$i'),
                    maxLines: 1,
                    softWrap: false,
                    style: theme.textTheme.secondary.copyWith(
                      color: addDays(week, i) == studyToday ? c.ink : null,
                      fontWeight: addDays(week, i) == studyToday
                          ? FontWeight.w500
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// A column of dots, [value] of them full from its foot; the last is as strong
// as its share.
class _Hours extends CustomPainter {
  const _Hours(
    this.value, {
    required this.of,
    required this.on,
    required this.off,
  });
  final double value;
  final int of;
  final Color on, off;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < of; i++) {
      final share = value - i;
      canvas.drawCircle(
        Offset(size.width / 2, size.height - 4 - i * 16),
        4,
        Paint()
          ..color = share <= 0.1
              ? off
              : share >= 0.95
              ? on
              : Color.lerp(off, on, share * 0.76)!,
      );
    }
  }

  @override
  bool shouldRepaint(_Hours old) =>
      old.value != value || old.of != of || old.on != on || old.off != off;
}
