part of '../stint_northern_lights.dart';

extension _Today on _WorkspaceState {
  Widget today() => screen(
    w.greeting,
    over: '${w.weekday(studyToday)}${w.dot}${w.shortDate(studyToday)}',
    actions: [
      KeyedSubtree(key: commandSpot, child: command),
      // A phone's bar has no place for Settings.
      if (phone)
        AuroraTooltip(
          message: w.settings,
          child: AuroraIconButton.plain(
            icon: const AuroraIcon(AuroraIcons.settings),
            semanticLabel: w.settings,
            onPressed: () => go(Place.settings),
          ),
        ),
      if (phone)
        AuroraIconButton(
          icon: const AuroraIcon(AuroraIcons.add),
          semanticLabel: w.newTask,
          onPressed: create,
        )
      else
        AuroraButton(
          icon: const AuroraIcon(AuroraIcons.add),
          onPressed: create,
          child: Text(w.newTask),
        ),
    ],
    (width) => dataBody(() => _todayBody(width)),
  );

  Widget _todayBody(double width) {
    final timer = KeyedSubtree(key: timerSpot, child: _timerCard(width));
    // Beside the plan the bars are as tall as its rows.
    final plan = KeyedSubtree(key: planSpot, child: _plan());
    final people = _people();
    final week = KeyedSubtree(
      key: weekSpot,
      child: _week(height: width >= 620 * em ? 248 : 196),
    );
    final blocks = _blocks(), later = _later(), feed = _feed();
    Widget stack(List<Widget> sections) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: sections,
    );
    if (width >= 940 * em) {
      return stack([
        timer,
        StintColumns(
          minWidth: 0,
          spacing: _gap,
          children: [plan, week, people],
        ),
        StintColumns(
          minWidth: 0,
          spacing: _gap,
          children: [blocks, later, feed],
        ),
      ]);
    }
    if (width >= 620 * em) {
      return stack([
        timer,
        StintColumns(minWidth: 0, spacing: _gap, children: [plan, week]),
        StintColumns(minWidth: 0, spacing: _gap, children: [people, blocks]),
        StintColumns(minWidth: 0, spacing: _gap, children: [later, feed]),
      ]);
    }
    return stack([timer, plan, week, people, blocks, later, feed]);
  }

  Widget _timerCard(double width) {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;
    final wide = width >= 620 * em;
    final clockStyle = type.display.copyWith(
      fontSize: wide ? 84 : 64,
      height: 1,
      color: active ? colors.ink : colors.inkMuted,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget clock(DateTime now) {
      final value = w.elapsed(
        timer == null ? Duration.zero : now.difference(timer.start),
      );
      return Semantics(
        identifier: 'stint-elapsed',
        label: w.elapsedLabel(value),
        excludeSemantics: true,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            // The digits read left to right in every language.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Transform.translate(
                // The first digit's own room, so that it stands in line with
                // the words above it.
                offset: Offset(
                  Directionality.of(context) == TextDirection.ltr
                      ? -clockStyle.fontSize! * 0.069
                      : clockStyle.fontSize! * 0.069,
                  0,
                ),
                child: Text.rich(
                  TextSpan(
                    children: [
                      for (final (i, digits) in value.split(':').indexed) ...[
                        if (i > 0)
                          TextSpan(
                            text: ':',
                            style: TextStyle(color: colors.inkFaint),
                          ),
                        // Only the seconds change all the time: they keep
                        // one width, the others stand as in a word.
                        TextSpan(
                          text: digits,
                          style: i < 2
                              ? const TextStyle(
                                  fontFeatures: [FontFeature('tnum', 0)],
                                )
                              : null,
                        ),
                      ],
                    ],
                  ),
                  key: const ValueKey('today-timer-digits'),
                  maxLines: 1,
                  style: clockStyle,
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Another task, from a menu of the open ones.
    Widget pick({required bool main}) => AuroraMenu(
      semanticLabel: active ? w.switchTask : w.startTimer,
      entries: [
        for (final item in choices.take(8))
          AuroraMenuEntry(
            label: w.text(item.title),
            onPressed: () => c.track(item.id),
          ),
      ],
      builder: (context, anchor) => main
          ? AuroraButton.primary(
              key: const ValueKey('today-action-first'),
              icon: const AuroraIcon(AuroraIcons.play),
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.startTimer),
            )
          : AuroraButton(
              key: const ValueKey('today-action-last'),
              icon: const AuroraIcon(AuroraIcons.swap),
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.switchTask),
            ),
    );

    final buttons = active
        ? [
            AuroraButton.primary(
              key: const ValueKey('today-action-first'),
              icon: const AuroraIcon(AuroraIcons.stop),
              onPressed: c.stopTimer,
              child: Text(w.stopTimer),
            ),
            pick(main: false),
          ]
        : [pick(main: true)];

    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          active ? w.runningTimer : w.stoppedTimer,
          key: const ValueKey('today-timer-label'),
          style: type.body.copyWith(color: colors.inkMuted),
        ),
        const SizedBox(height: 8),
        Text(
          active ? w.text(task.title) : w.chooseTask,
          key: const ValueKey('today-timer-title'),
          style: type.title,
        ),
        // The card keeps its lines when the timer stops, so that the page
        // below stays where it is.
        Text(
          active
              ? '${c.projectName(task.project)}${w.dot}${w.since(timer.start)}'
              : '',
          style: type.secondary,
        ),
      ],
    );

    return AuroraCard(
      key: const ValueKey('today-timer-card'),
      running: active,
      style: AuroraStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.fromLTRB(
            wide ? 20 : 18,
            wide ? 22 : 18,
            wide ? 20 : 18,
            18,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Expanded(child: words),
                ...buttons.reversed,
              ],
            )
          else
            words,
          SizedBox(height: wide ? 34 : 24),
          if (timer == null)
            clock(c.repository.now())
          else
            StreamBuilder<DateTime>(
              stream: c.ticks(const Duration(seconds: 1)),
              initialData: c.repository.now(),
              builder: (_, time) => clock(time.data!),
            ),
          const SizedBox(height: 10),
          StreamBuilder<DateTime>(
            stream: c.ticks(const Duration(minutes: 1)),
            initialData: c.repository.now(),
            builder: (_, time) {
              final now = active ? c.estimateAt(time.data!) : null;
              if (now == null) return Text('', style: type.secondary);
              return Text(
                w.spentOfEstimate(now.spent, now.estimate),
                style: type.secondary.copyWith(
                  color: now.spent > now.estimate ? colors.warning : colors.ink,
                ),
              );
            },
          ),
          if (!wide) ...[
            const SizedBox(height: 18),
            buttons.length == 1
                ? buttons.single
                : StintPair(
                    first: buttons.first,
                    second: buttons.last,
                    spacing: 8,
                    runSpacing: 8,
                  ),
          ],
          // Room for the light under everything that is read or pressed.
          SizedBox(height: _unlit(context) ? 4 : 56),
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
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tasks.isEmpty) AuroraListTile(title: Text(w.noTasksToday)),
          for (final task in tasks) _planRow(task),
          AuroraListTile(
            leading: const _Lead(child: AuroraIcon(AuroraIcons.forward)),
            title: Text(w.viewTasks),
            trailing: Text(w.number(c.openTasks.length)),
            onTap: () => go(Place.tasks),
          ),
        ],
      ),
    );
  }

  Widget _planRow(Task task) => MergeSemantics(
    key: ValueKey('plan-${task.id}'),
    child: Semantics(
      checked: task.done,
      child: AuroraListTile(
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

  Widget _week({double height = 196}) {
    final monday = mondayOf(studyToday);
    return _Section(
      key: const ValueKey('today-chart'),
      title: w.hoursThisWeek,
      aside: w.duration(c.totalMinutes(monday)),
      child: _WeekChart(
        words: w,
        daily: c.dailyMinutes(monday),
        week: monday,
        height: height,
      ),
    );
  }

  Widget _people() => _Section(
    key: const ValueKey('today-team'),
    title: w.teamActivity,
    rows: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in team)
          AuroraListTile(
            leading: AuroraAvatar(
              key: ValueKey('today-team-lead-${p.id}'),
              initials: _initials(w.text(p.name)),
              // Only the timer that runs here is lit: everybody has a task.
              active: p.id == 'maya' && c.data.timer != null,
            ),
            title: Text(w.text(p.name)),
            subtitle: Text(switch (c.currentTask(p.id)) {
              final task? => w.text(task.title),
              null => w.notTracking,
            }),
          ),
      ],
    ),
  );

  Widget _blocks() {
    final entries = c.todayBlocks;
    return _Section(
      key: const ValueKey('today-blocks'),
      title: w.timeBlocks,
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (entries.isEmpty) AuroraListTile(title: Text(w.noBlocks)),
          for (final entry in entries)
            AuroraListTile(
              title: Text(w.text(entry.note)),
              subtitle: Text(c.projectName(entry.project)),
              trailing: Text(w.timeRange(entry)),
            ),
        ],
      ),
    );
  }

  Widget _later() {
    final upcoming = c.laterThisWeek;
    return _Section(
      key: const ValueKey('today-later'),
      title: w.laterThisWeek,
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (upcoming.isEmpty) AuroraListTile(title: Text(w.allClear)),
          for (final t in upcoming)
            AuroraListTile(
              title: Text(w.text(t.title)),
              subtitle: Text(c.projectName(t.project)),
              trailing: Text(w.weekday(t.due)),
              onTap: () => open(t),
            ),
        ],
      ),
    );
  }

  Widget _feed() => StreamBuilder<DateTime>(
    stream: c.ticks(const Duration(minutes: 1)),
    initialData: c.repository.now(),
    builder: (_, time) => _Section(
      key: const ValueKey('today-feed'),
      title: w.recentActivity,
      rows: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (c.data.activity.isEmpty)
            AuroraListTile(title: Text(w.noActivity)),
          for (final event in c.data.activity.take(5))
            AuroraListTile(
              title: Text(w.eventAction(event, c.personName(event.person))),
              subtitle: Text(w.text(event.subject)),
              trailing: Text(w.timeAgo(event.at, time.data!)),
            ),
        ],
      ),
    ),
  );
}

// What leads a row, in one width so that the titles share an edge.
class _Lead extends StatelessWidget {
  const _Lead({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 22,
    child: Center(widthFactor: 1, heightFactor: 1, child: child),
  );
}

// A row's box: it shows what the row's own press sets.
class _RowBox extends StatelessWidget {
  const _RowBox({required this.on});
  final bool on;
  @override
  Widget build(BuildContext context) {
    final c = AuroraTheme.of(context).colors;
    return _Shown(
      child: AuroraCheckbox(
        value: on,
        onChanged: (_) {},
        // What is done is a quiet grey: light is for what runs.
        style: on
            ? AuroraEffects.plain.asStyle().merge(
                AuroraStyle(
                  backgroundColor: WidgetStatePropertyAll(c.chosen),
                  iconColor: WidgetStatePropertyAll(c.inkMuted),
                ),
              )
            : AuroraEffects.plain.asStyle(),
      ),
    );
  }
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

// A week in seven bars.
class _WeekChart extends StatelessWidget {
  const _WeekChart({
    required this.words,
    required this.daily,
    required this.week,
    required this.height,
  });
  final StintWords words;
  final double height;

  /// Its Monday.
  final DateTime week;
  final List<int> daily;

  @override
  Widget build(BuildContext context) => _Bars(
    height: height,
    bars: [
      for (final (i, minutes) in daily.indexed)
        (
          value: minutes.toDouble(),
          now: addDays(week, i) == studyToday,
          name: words.weekdayShort(addDays(week, i)),
          letter: words.weekdayNarrow(addDays(week, i)),
          spoken:
              '${words.weekday(addDays(week, i))}, ${words.duration(minutes)}',
        ),
    ],
  );
}

/// A bar: its name, a letter for it where the names would touch, what a
/// screen reader says, and whether it is the one of now.
typedef _Bar = ({
  double value,
  bool now,
  String name,
  String letter,
  String spoken,
});

// Bars over their names, the one of now lit from its top.
class _Bars extends StatelessWidget {
  const _Bars({required this.bars, required this.height, this.grows = false});
  final List<_Bar> bars;
  final double height;

  /// Whether they grow from the ground as they come.
  final bool grows;

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final c = theme.colors;
    final most = bars.fold<double>(1, (most, bar) => math.max(most, bar.value));
    final style = theme.textTheme.secondary;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final letters = bars.any(
            (bar) =>
                textWidth(context, bar.name, style) >
                box.maxWidth / bars.length - 6,
          );
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, bar) in bars.indexed)
                Expanded(
                  child: Semantics(
                    label: bar.spoken,
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: grows ? 0 : null,
                                end: math.max(bar.value / most, 0.03),
                              ),
                              duration:
                                  grows &&
                                      !MediaQuery.disableAnimationsOf(context)
                                  ? const Duration(milliseconds: 420)
                                  : Duration.zero,
                              curve: Curves.easeOutCubic,
                              builder: (context, share, bar) =>
                                  FractionallySizedBox(
                                    heightFactor: share,
                                    child: bar,
                                  ),
                              child: _bar(
                                context,
                                now: bar.now,
                                empty: bar.value == 0,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        Text(
                          letters ? bar.letter : bar.name,
                          key: ValueKey('today-day-label-$i'),
                          maxLines: 1,
                          softWrap: false,
                          style: style.copyWith(color: bar.now ? c.ink : null),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _bar(BuildContext context, {required bool now, required bool empty}) {
    final theme = AuroraTheme.of(context);
    final c = theme.colors;
    final plain = _unlit(context);
    return AuroraSurface(
      face: AuroraFace(
        fill: now && plain ? c.ink : c.bar,
        hairline: 0,
        radius: empty ? 3 : 8,
        reach: 0,
        flare: now && !empty && !plain
            ? const AuroraFlare(width: 1, height: 46, fromTop: true)
            : null,
      ),
      child: const SizedBox(width: 28, height: double.infinity),
    );
  }
}
