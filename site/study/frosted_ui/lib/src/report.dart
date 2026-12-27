part of '../stint_frosted.dart';

/// What everybody's week went into: people and agents by project, and the
/// finished tasks that took longer than planned.
class _WeekReport extends StatelessWidget {
  const _WeekReport(this.week, {required this.wide});

  /// The week's Monday.
  final DateTime week;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    int hours(Iterable<String> who, DateTime week) => who.fold(
      0,
      (sum, id) =>
          sum + crew.byProject(id, week: week).fold(0, (a, p) => a + p.$2),
    );
    final people = [for (final person in team) person.id];
    final helpers = [for (final agent in agents) agent.id];
    final measured = c.measuredTasks;
    FrostedStat total(String label, List<String> who) {
      final now = hours(who, week),
          change = now - hours(who, addDays(week, -7));
      return FrostedStat(
        label: label,
        value: w.duration(now),
        valueParts: w.durationParts(now),
        change: change == 0 || now == 0 ? null : w.duration(change.abs()),
        trend: change == 0 || now == 0
            ? null
            : change > 0
            ? RawStatTrend.up
            : RawStatTrend.down,
        comparison: change == 0 || now == 0 || context.isPhone
            ? null
            : w.weekBefore,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        StintColumns(
          minWidth: 150,
          spacing: context.isPhone ? 12 : 16,
          children: [
            total('People', people),
            total('Agents', helpers),
            // On a phone it stands with the tasks that didn't hold theirs.
            if (measured.isNotEmpty && !context.isPhone)
              FrostedStat(
                label: w.withinEstimate,
                value: w.countOf(c.withinEstimate, measured.length),
                footnote: w.finishedTasks,
              ),
          ],
        ),
        _WhoAndWhat(week),
        _TookLonger(wide: wide),
      ],
    );
  }
}

/// A line for each teammate and a column for each project.
class _WhoAndWhat extends StatelessWidget {
  const _WhoAndWhat(this.week);
  final DateTime week;

  @override
  Widget build(BuildContext context) {
    final crew = context.crew, c = crew.c, w = c.words;
    final everybody = {
      for (final who in _everybody)
        who: {
          for (final (project, minutes) in crew.byProject(who, week: week))
            project: minutes,
        },
    };
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    final worked = [
      for (final project in c.projects)
        if (everybody.values.any((by) => by.containsKey(project.id)))
          project.id,
    ];
    if (worked.isEmpty) return FrostedEmptyState(title: Text(w.noEntries));
    final strong = context.type.bodyMedium.tabular.copyWith(
      fontWeight: FontWeight.w600,
      color: context.ink.textPrimary,
    );
    Text figure(int minutes, {bool bold = false}) => Text(
      minutes == 0 ? '–' : w.duration(minutes),
      style: bold
          ? strong
          : context.type.bodyMedium.tabular.copyWith(
              color: minutes == 0 ? context.ink.textTertiary : null,
            ),
    );
    if (context.isPhone || largeText(context)) {
      return FrostedListSection(
        title: const Text('Who worked on what'),
        hairlines: true,
        rows: [
          for (final MapEntry(key: who, value: by) in everybody.entries)
            if (by.isNotEmpty)
              FrostedListTile(
                leading: _Face(who),
                title: Text(c.personName(who)),
                titleLines: 1,
                meta: Text(
                  [
                    for (final MapEntry(key: project, value: minutes)
                        in by.entries)
                      '${c.projectName(project)} ${w.duration(minutes)}',
                  ].join('\n'),
                  maxLines: 6,
                ),
                trailing: figure(sum(by.values), bold: true),
                onPressed: who == 'maya'
                    ? null
                    : () => context.host.message(who),
              ),
        ],
      );
    }
    return _Section(
      title: 'Who worked on what',
      child: FrostedTable(
        semanticsLabel: 'Who worked on what',
        minColumnWidth: 110,
        // The section's card is its ground.
        style: const FrostedStyle(
          backgroundColor: WidgetStatePropertyAll(Color(0x00000000)),
          side: WidgetStatePropertyAll(BorderSide.none),
          shadows: WidgetStatePropertyAll([]),
          padding: WidgetStatePropertyAll(EdgeInsets.zero),
        ),
        columns: [
          const FrostedTableColumn(Text('Name'), flex: 2),
          for (final project in worked)
            FrostedTableColumn(Text(c.projectName(project)), numeric: true),
          const FrostedTableColumn(Text('Total'), numeric: true),
        ],
        rows: [
          for (final MapEntry(key: who, value: by) in everybody.entries)
            if (by.isNotEmpty)
              [
                Row(
                  spacing: 10,
                  children: [
                    _Face(who, size: 28),
                    Expanded(
                      child: Text(c.personName(who), style: context.rowStyle),
                    ),
                  ],
                ),
                for (final project in worked) figure(by[project] ?? 0),
                figure(sum(by.values), bold: true),
              ],
          [
            Text('Everybody', style: strong),
            for (final project in worked)
              figure(
                sum([for (final by in everybody.values) by[project] ?? 0]),
                bold: true,
              ),
            figure(
              sum([for (final by in everybody.values) sum(by.values)]),
              bold: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// The finished tasks that ran past their estimate, the furthest first.
class _TookLonger extends StatelessWidget {
  const _TookLonger({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final c = context.crew.c, w = c.words;
    int over(Task task) => c.data.tracked[task.id]! - task.estimate;
    final late = [
      for (final task in c.measuredTasks)
        if (over(task) > 0) task,
    ]..sort((a, b) => over(b).compareTo(over(a)));
    if (late.isEmpty) return const SizedBox.shrink();
    return FrostedListSection(
      title: const Text('Took longer than planned'),
      aside: wide ? null : Text('${late.length} of ${c.measuredTasks.length}'),
      hairlines: true,
      rows: [
        for (final task in late)
          FrostedListTile(
            leading: _ProjectMark(task.project, small: true),
            title: Text(w.text(task.title)),
            meta: Text(
              '${w.duration(c.data.tracked[task.id]!)} instead of '
              '${w.duration(task.estimate)}',
            ),
            trailing: Text(
              '+${w.duration(over(task))}',
              style: context.type.bodyMedium.tabular.copyWith(
                fontWeight: FontWeight.w600,
                color: context.ink.textPrimary,
              ),
            ),
            onPressed: () => context.host.open(task),
          ),
      ],
    );
  }
}
