import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawStatGroup;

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
        RawStatGroup(
          child: kit.figures(context, [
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
        ),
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
class _WhoAndWhat extends StatelessWidget {
  const _WhoAndWhat(this.week);

  final DateTime week;

  /// What the looks need at most along a line of the list beside its words: the
  /// face, the room round it and the edges.
  static const _aroundWords = 100.0;

  @override
  Widget build(BuildContext context) {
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
    final sums = [for (final by in minutesOf.values) sum(by.values)];
    // The hours and the minutes of a project stand on one line where they have room
    // beside the face and the sum; elsewhere on two. In one piece they would break
    // inside a word there.
    final font = DefaultTextStyle.of(context).style;
    final edges = MediaQuery.textScalerOf(context).scale(_aroundWords);
    final sumWidth = widestOf(
      context,
      sums.map(w.duration),
      font.merge(_strong(context)),
      least: 0,
    );
    final quiet = font.merge(kit.text(context).quiet);
    // Where not even "46 min" has room beside the sum, the sum stands under the name.
    final pieces = [
      for (final by in minutesOf.values)
        for (final minutes in by.values) ...w.duration(minutes).split(' '),
    ];
    final besideSum =
        edges + sumWidth + widestOf(context, pieces, quiet, least: 0);
    String hours(int minutes, double width) {
      final said = w.duration(minutes);
      final joined = said.replaceAll(' ', '\u{a0}');
      final around = width >= besideSum ? edges + sumWidth : edges;
      final needs = around + widestOf(context, [joined], quiet, least: 0);
      return width >= needs ? joined : said;
    }

    Widget list(double width) => kit.list(
      context,
      title: w.whoWorkedOnWhat,
      rows: [
        for (final MapEntry(key: who, value: by) in minutesOf.entries)
          kit.row(
            context,
            leading: ExcludeSemantics(
              child: kit.face(context, who, size: kit.faceOverMarks),
            ),
            title: c.personName(who),
            titleLines: 1,
            facts: [
              if (width < besideSum)
                '${w.total} ${hours(sum(by.values), width)}',
              for (final MapEntry(key: project, value: minutes) in by.entries)
                '${c.projectName(project)} '
                    '${hours(minutes, width)}',
            ].join('\n'),
            factLines: 12,
            trailing: width < besideSum
                ? null
                : KitText(w.duration(sum(by.values)), style: _strong(context)),
            onPressed: who == 'maya' ? null : () => context.host.message(who),
          ),
      ],
    );
    if (context.isPhone || largeText(context)) {
      return LayoutBuilder(builder: (context, box) => list(box.maxWidth));
    }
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
    double column(String name, Iterable<int> minutes, Iterable<int> sums) => [
      widestOf(
        context,
        set.wraps ? name.split(' ') : [name],
        set.head,
        least: 0,
        gap: set.cell,
      ),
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
    final columns = [
      for (final project in worked)
        column(
          c.projectName(project),
          [for (final by in minutesOf.values) by[project] ?? 0],
          [sum(minutesOf.values.map((by) => by[project] ?? 0))],
        ),
      column(w.total, const [], [...sums, sum(sums)]),
    ];
    final widest = [names / 2, ...columns].reduce(math.max);
    final needs =
        set.around +
        (set.even
            ? widest * (columns.length + 2)
            : columns.fold(names, (all, column) => all + column));
    return LayoutBuilder(
      builder: (context, box) =>
          box.maxWidth >= needs ? table() : list(box.maxWidth),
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
            // The plan, at its end, is what the row is about.
            factLines: 6,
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
