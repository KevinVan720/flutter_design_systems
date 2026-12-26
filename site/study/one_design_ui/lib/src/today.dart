part of '../stint_one_design.dart';

extension _Today on _WorkspaceState {
  Widget today() {
    final left = c.todayTasks.where((t) => !t.done).length;
    return screen(
      title: w.today,
      largeTitle: w.greeting,
      subtitle: left == 0 ? w.allClear : w.openTaskCount(left),
      actions: [
        KeyedSubtree(key: commandSpot, child: command),
        if (!wide)
          OneTooltip(
            message: w.settings,
            child: OneIconButton.plain(
              icon: const OneIcon(OneIcons.settingsOutline),
              semanticLabel: w.settings,
              onPressed: () => go(Place.settings),
            ),
          ),
      ],
      slivers: (width) => [
        SliverToBoxAdapter(child: dataBody(() => _todayBody(width))),
      ],
    );
  }

  Widget _todayBody(double width) {
    final timer = KeyedSubtree(key: timerSpot, child: _timerCard());
    final counts = _counts();
    final plan = KeyedSubtree(key: planSpot, child: _plan());
    final week = KeyedSubtree(key: weekSpot, child: _week());
    final feed = _feed(), people = _people();
    final blocks = _blocks(), later = _later();
    // A group with a name over it brings its own room.
    Widget stack(List<Widget> blocks) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: blocks,
    );
    const room = SizedBox(height: _gap);
    if (width >= 760 * em) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: _gap,
        children: [
          Expanded(child: stack([counts, room, timer, plan, later, blocks])),
          Expanded(child: stack([week, people, feed])),
        ],
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: math.max(640, 640 * em)),
        child: stack([
          counts,
          room,
          timer,
          plan,
          later,
          room,
          week,
          people,
          blocks,
          feed,
        ]),
      ),
    );
  }

  // How many tasks there are, by three questions, as small cards to press.
  Widget _counts() {
    final open = c.openTasks;
    void show({Set<String> of = const {}}) {
      search.clear();
      c.filter(
        (f) => f
          ..reset()
          ..status = TaskStatus.open
          ..assignees = of,
      );
      go(Place.tasks);
    }

    return StintColumns(
      minWidth: 100 * em,
      spacing: 10,
      children: [
        _Count(
          icon: OneIcons.calendarFilled,
          color: const Color(0xFFFF827E),
          label: w.today,
          value: w.number(c.todayTasks.where((t) => !t.done).length),
          onTap: show,
        ),
        _Count(
          icon: OneIcons.clockFilled,
          color: const Color(0xFF79BCFD),
          label: w.open,
          value: w.number(open.length),
          onTap: show,
        ),
        _Count(
          icon: OneIcons.star,
          color: const Color(0xFFFFD046),
          label: c.personName('maya'),
          value: w.number(open.where((t) => t.assignee == 'maya').length),
          onTap: () => show(of: {'maya'}),
        ),
      ],
    );
  }

  Widget _timerCard() {
    final timer = c.data.timer, task = c.currentTask('maya');
    final active = timer != null && task != null;
    final choices = c.openTasks.where((t) => t.id != timer?.taskId).toList();
    final colors = theme.colors, type = theme.textTheme;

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
              child: Text(
                value,
                key: const ValueKey('today-timer-digits'),
                maxLines: 1,
                style: type.display.copyWith(
                  color: active ? colors.ink : colors.inkMuted,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Another task, from a menu of the open ones.
    Widget pick({required bool main}) => OneMenu(
      semanticLabel: active ? w.switchTask : w.startTimer,
      entries: [
        for (final item in choices.take(8))
          OneMenuEntry(
            label: w.text(item.title),
            onPressed: () => c.track(item.id),
          ),
      ],
      builder: (context, anchor) => main
          ? OneButton.primary(
              size: OneButtonSize.medium,
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.startTimer),
            )
          : OneButton(
              size: OneButtonSize.medium,
              onPressed: choices.isEmpty ? null : anchor.toggle,
              child: Text(w.switchTask),
            ),
    );

    return OneCard(
      key: const ValueKey('today-timer-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            active ? w.since(timer.start) : w.stoppedTimer,
            style: type.secondary,
          ),
          if (timer == null)
            clock(c.repository.now())
          else
            StreamBuilder<DateTime>(
              stream: c.ticks(const Duration(seconds: 1)),
              initialData: c.repository.now(),
              builder: (_, time) => clock(time.data!),
            ),
          const SizedBox(height: 2),
          Text(
            active ? w.text(task.title) : w.chooseTask,
            style: type.bodyStrong,
          ),
          if (active) Text(c.projectName(task.project), style: type.secondary),
          const SizedBox(height: 16),
          active
              ? StintPair(
                  first: pick(main: false),
                  second: OneButton.primary(
                    size: OneButtonSize.medium,
                    onPressed: c.stopTimer,
                    child: Text(w.stopTimer),
                  ),
                  spacing: 10,
                  runSpacing: 10,
                )
              : pick(main: true),
        ],
      ),
    );
  }

  Widget _rows(String title, List<Widget> rows, {Key? key}) =>
      OneListGroup(key: key, header: Text(title), children: rows);

  Widget _plan() {
    final tasks = c.todayTasks;
    return _rows(
      key: const ValueKey('today-plan-face'),
      w.dayHeading(studyToday),
      [
        if (tasks.isEmpty) OneListTile(title: Text(w.noTasksToday)),
        for (final task in tasks)
          _taskRow(task, end: w.duration(task.estimate), plain: true),
      ],
    );
  }

  Widget _week() {
    final monday = mondayOf(studyToday);
    final total = c.totalMinutes(monday), type = theme.textTheme;
    return OneCard(
      key: const ValueKey('today-chart'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(w.hoursThisWeek, style: type.control),
          const SizedBox(height: 2),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              Text(w.duration(total), style: type.headline),
              Text(
                w.ofTarget(total, c.settings.weekTarget),
                style: type.secondary,
              ),
            ],
          ),
          const SizedBox(height: 22),
          _weekBars(monday),
        ],
      ),
    );
  }

  /// The days of the week from [monday], today's with its hours over it.
  Widget _weekBars(DateTime monday) {
    final days = c.dailyMinutes(monday);
    final now = studyToday.difference(monday).inDays;
    return OneBarChart(
      semanticLabel: w.hoursThisWeek,
      categories: [
        for (var i = 0; i < days.length; i++)
          large
              ? w.weekdayNarrow(addDays(monday, i))
              : w.weekdayShort(addDays(monday, i)),
      ],
      series: [
        _series(w.hoursThisWeek, [for (final minutes in days) minutes / 60]),
      ],
      highlighted: now >= 0 && now < days.length
          ? OneChartPointRef(0, now)
          : null,
      valueFormat: w.hoursFormat,
    );
  }

  Widget _people() => _rows(key: const ValueKey('today-team'), w.teamActivity, [
    for (final p in team)
      OneListTile(
        leading: face(p.id),
        title: Text(w.text(p.name)),
        subtitle: Text(switch (c.currentTask(p.id)) {
          final task? => w.text(task.title),
          null => w.notTracking,
        }),
      ),
  ]);

  Widget _blocks() {
    final entries = c.todayBlocks;
    return _rows(key: const ValueKey('today-blocks'), w.timeBlocks, [
      if (entries.isEmpty) OneListTile(title: Text(w.noBlocks)),
      for (final entry in entries)
        OneListTile(
          title: Text(w.text(entry.note)),
          subtitle: Text(c.projectName(entry.project)),
          trailing: Text(w.timeRange(entry)),
        ),
    ]);
  }

  Widget _later() {
    final upcoming = c.laterThisWeek;
    return _rows(key: const ValueKey('today-later'), w.laterThisWeek, [
      if (upcoming.isEmpty) OneListTile(title: Text(w.allClear)),
      for (final t in upcoming)
        OneListTile(
          title: Text(w.text(t.title)),
          subtitle: Text(c.projectName(t.project)),
          trailing: Text(w.weekdayShort(t.due)),
          onTap: () => open(t),
        ),
    ]);
  }

  Widget _feed() => StreamBuilder<DateTime>(
    stream: c.ticks(const Duration(minutes: 1)),
    initialData: c.repository.now(),
    builder: (_, time) =>
        _rows(key: const ValueKey('today-feed'), w.recentActivity, [
          if (c.data.activity.isEmpty) OneListTile(title: Text(w.noActivity)),
          for (final event in c.data.activity.take(5))
            OneListTile(
              leading: face(event.person),
              title: Text(w.eventAction(event, c.personName(event.person))),
              subtitle: Text(w.text(event.subject)),
              trailing: Text(w.timeAgo(event.at, time.data!)),
            ),
        ]),
  );
}

// A small card with a number on it, to press.
class _Count extends StatelessWidget {
  const _Count({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
  });
  final OneIconData icon;
  final Color color;
  final String label, value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final type = OneTheme.of(context).textTheme;
    return OneCard(
      onTap: onTap,
      style: const OneStyle(
        padding: WidgetStatePropertyAll(EdgeInsets.fromLTRB(13, 14, 13, 11)),
        borderRadius: WidgetStatePropertyAll(
          BorderRadius.all(Radius.circular(24)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 13,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OneIcon(icon, size: 22.5, color: color),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: 6,
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.caption,
                ),
              ),
              Text(value, style: type.control),
            ],
          ),
        ],
      ),
    );
  }
}
