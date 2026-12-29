import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../stint_core.dart';
import 'faces.dart';
import 'kit.dart';
import 'studio.dart';

/// What everybody's week went into: people and agents by project, and the
/// finished tasks that took longer than planned.
class WeekReport extends StatelessWidget {
  const WeekReport(this.week, {super.key, required this.wide});

  /// The week's Monday.
  final DateTime week;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    int hours(Iterable<String> who, DateTime week) => who.fold(
      0,
      (sum, id) =>
          sum + crew.byProject(id, week: week).fold(0, (a, p) => a + p.$2),
    );
    StudioFigure total(String label, List<String> who) {
      final now = hours(who, week);
      return StudioFigure(
        label,
        minutes: now,
        change: now == 0 ? 0 : now - hours(who, addDays(week, -7)),
        beside: context.isPhone ? null : w.weekBefore,
      );
    }

    final measured = c.measuredTasks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kit.apart(16),
      children: [
        kit.figures(context, [
          total(w.people, [for (final person in team) person.id]),
          total(w.agentsTitle, [for (final agent in agents) agent.id]),
          // On a phone it stands with the tasks that didn't hold theirs.
          if (measured.isNotEmpty && !context.isPhone)
            StudioFigure(
              w.withinEstimate,
              value: w.countOf(c.withinEstimate, measured.length),
              note: w.finishedTasks,
            ),
        ]),
        _WhoAndWhat(week),
        _TookLonger(wide: wide),
      ],
    );
  }
}

// A length at a row's end or in the last column.
TextStyle _strong(BuildContext context) {
  final text = context.kit.text(context);
  return text.reading.copyWith(
    fontWeight: FontWeight.w600,
    color: text.row.color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}

/// A line for each teammate and a column for each project.
class _WhoAndWhat extends StatefulWidget {
  const _WhoAndWhat(this.week);

  final DateTime week;

  @override
  State<_WhoAndWhat> createState() => _WhoAndWhatState();
}

class _WhoAndWhatState extends State<_WhoAndWhat> {
  /// How wide the look's table is where the page is narrower, once it has been
  /// seen; it is as wide as long as its words and their size stay [_set].
  double? _needs;
  Object? _set;

  @override
  void didUpdateWidget(_WhoAndWhat old) {
    super.didUpdateWidget(old);
    if (old.week != widget.week) _needs = null;
  }

  @override
  Widget build(BuildContext context) {
    final week = widget.week;
    final kit = context.kit, crew = context.crew, c = crew.c, w = c.words;
    final minutesOf = {
      for (final who in everybody)
        if (crew.byProject(who, week: week) case final by when by.isNotEmpty)
          who: {for (final (project, minutes) in by) project: minutes},
    };
    int sum(Iterable<int> minutes) => minutes.fold(0, (a, b) => a + b);
    final worked = [
      for (final project in c.projects)
        if (minutesOf.values.any((by) => by.containsKey(project.id)))
          project.id,
    ];
    if (worked.isEmpty) return kit.empty(context, title: w.noEntries);
    Widget list() => kit.list(
      context,
      title: w.whoWorkedOnWhat,
      rows: [
        for (final MapEntry(key: who, value: by) in minutesOf.entries)
          kit.row(
            context,
            leading: kit.face(context, who, size: kit.faceOverMarks),
            title: c.personName(who),
            titleLines: 1,
            facts: [
              for (final MapEntry(key: project, value: minutes) in by.entries)
                '${c.projectName(project)} ${w.duration(minutes)}',
            ].join('\n'),
            factLines: 6,
            trailing: KitText(
              w.duration(sum(by.values)),
              style: _strong(context),
            ),
            onPressed: who == 'maya' ? null : () => context.host.message(who),
          ),
      ],
    );
    if (context.isPhone || largeText(context)) return list();
    Widget table() => kit.section(
      context,
      title: w.whoWorkedOnWhat,
      child: kit.hoursTable(
        context,
        label: w.whoWorkedOnWhat,
        projects: worked,
        rows: [
          for (final MapEntry(key: who, value: by) in minutesOf.entries)
            (who, [for (final project in worked) by[project] ?? 0]),
        ],
      ),
    );
    final set = kit.hoursTableWords(context);
    if (set == null) {
      final now = (
        w.language,
        MediaQuery.textScalerOf(context),
        kit.text(context).row,
      );
      if (_set != now) {
        _set = now;
        _needs = null;
      }
      return LayoutBuilder(
        builder: (context, box) => switch (_needs) {
          final needs? when box.maxWidth < needs => list(),
          // A table that has to be pulled along shows no total: it says so
          // itself, and a list as on a phone takes its place.
          _ => NotificationListener<ScrollMetricsNotification>(
            onNotification: (scroll) {
              final hidden = scroll.metrics.maxScrollExtent;
              if (scroll.metrics.axis == Axis.horizontal && hidden > .5) {
                setState(() => _needs = box.maxWidth + hidden);
              }
              return false;
            },
            child: table(),
          ),
        },
      );
    }
    double column(String name, Iterable<int> minutes, Iterable<int> sums) => [
      widestOf(context, [name], set.head, least: 0, gap: set.cell),
      widestOf(
        context,
        minutes.map(w.duration),
        set.body,
        least: 0,
        gap: set.cell,
      ),
      widestOf(
        context,
        sums.map(w.duration),
        set.strong,
        least: 0,
        gap: set.cell,
      ),
    ].reduce(math.max);
    final sums = [for (final by in minutesOf.values) sum(by.values)];
    final names = [
      widestOf(
        context,
        minutesOf.keys.map(c.personName),
        set.body,
        least: 0,
        // After the face and the room behind it.
        gap: 32 + set.cell,
      ),
      widestOf(context, [w.name], set.head, least: 0, gap: set.cell),
      widestOf(context, [w.everybody], set.strong, least: 0, gap: set.cell),
    ].reduce(math.max);
    final needs = [
      set.around,
      names,
      for (final project in worked)
        column(
          c.projectName(project),
          [for (final by in minutesOf.values) by[project] ?? 0],
          [sum(minutesOf.values.map((by) => by[project] ?? 0))],
        ),
      column(w.total, const [], [...sums, sum(sums)]),
    ].reduce((a, b) => a + b);
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= needs ? table() : list(),
    );
  }
}

/// The finished tasks that ran past their estimate, the furthest first.
class _TookLonger extends StatelessWidget {
  const _TookLonger({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final kit = context.kit, c = context.crew.c, w = c.words;
    int over(Task task) => c.data.tracked[task.id]! - task.estimate;
    final late = [
      for (final task in c.measuredTasks)
        if (over(task) > 0) task,
    ]..sort((a, b) => over(b).compareTo(over(a)));
    if (late.isEmpty) return const SizedBox.shrink();
    return kit.list(
      context,
      title: w.tookLonger,
      aside: wide ? null : w.countOf(late.length, c.measuredTasks.length),
      rows: [
        for (final task in late)
          kit.row(
            context,
            leading: kit.projectMark(context, task.project, small: true),
            title: w.text(task.title),
            facts: w.insteadOf(c.data.tracked[task.id]!, task.estimate),
            trailing: KitText(
              '+${w.duration(over(task))}',
              style: _strong(context),
            ),
            onPressed: () => context.host.open(task),
          ),
      ],
    );
  }
}
