part of '../stint_pixel_art.dart';

extension _Time on _WorkspaceState {
  Widget time() {
    final view = c.timeView;
    return _Page(
      title: w.time,
      acts: [
        if (context.isPhone)
          _IconAct(icon: PixelIcons.add, label: w.addEntry, act: addTime)
        else
          kit.button(
            context,
            w.addEntry,
            addTime,
            sign: kit.sign(StudioSign.add),
          ),
        ?searchAct,
      ],
      views: PixelTabBar(
        semanticLabel: w.time,
        expand: context.isPhone,
        selectedIndex: view.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
        tabs: [
          for (final view in TimeView.values)
            PixelTab(label: Text(w.timeView(view))),
        ],
      ),
      body: WhenReady(
        this,
        builder: (_) => LayoutBuilder(
          builder: (context, box) {
            final grid = context.grid;
            final wide = box.maxWidth / StintTextSize.of(context) >= 820;
            const week = _WeekSheet(), days = _EntryDays();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: grid.art(8),
              children: [
                _weekLine(),
                switch (view) {
                  TimeView.report => _On(
                    _Ground.window,
                    child: WeekReport(c.week, wide: wide),
                  ),
                  TimeView.timesheet when wide => Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: grid.art(grid.floor(box.maxWidth) * 5 ~/ 11),
                        child: week,
                      ),
                      SizedBox(width: kit.gutter),
                      const Expanded(child: days),
                    ],
                  ),
                  TimeView.timesheet => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: grid.art(10),
                    children: const [week, days],
                  ),
                },
              ],
            );
          },
        ),
      ),
    );
  }

  /// The week in view, and the ways to the one before and the one after.
  Widget _weekLine() {
    final range = Semantics(
      header: true,
      child: _set(w.weekRange(c.week), context.px.textTheme.title),
    );
    // On a short line the dates stand over the keys.
    final under = context.isShort;
    final line = Row(
      children: [
        if (under) const Spacer() else Expanded(child: range),
        const PixelGapX(5),
        _IconAct(
          icon: PixelIcons.chevronStart,
          label: w.previousWeek,
          act: () => c.shiftWeek(-1),
        ),
        const PixelGapX(4),
        _IconAct(
          icon: PixelIcons.chevronEnd,
          label: w.nextWeek,
          act: () => c.shiftWeek(1),
        ),
      ],
    );
    return under
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [range, line],
          )
        : line;
  }
}

/// The week's hours as one figure against its target, and each day's under it.
class _WeekSheet extends StatefulWidget {
  const _WeekSheet();

  @override
  State<_WeekSheet> createState() => _WeekSheetState();
}

class _WeekSheetState extends State<_WeekSheet> {
  /// The day whose column was pressed, in the week it was.
  (DateTime, int)? pressed;

  @override
  Widget build(BuildContext context) {
    final t = context.px, text = context.kit.text(context);
    final c = context.crew.c, w = c.words;
    final week = c.week, daily = c.dailyMinutes(week);
    final total = c.totalMinutes(week), target = c.settings.weekTarget;
    // One day is lit: the one pressed, else today, else the week's longest.
    final lit = switch (pressed) {
      (final of, final day) when of == week => day,
      _ when week == mondayOf(studyToday) => studyToday.weekday - 1,
      _ => daily.indexOf(daily.reduce(math.max)),
    };
    return PixelCard(
      padding: 8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _set(w.weekTotal, text.quiet),
          const PixelGapY(3),
          PixelText(w.duration(total), fit: true, style: t.textTheme.display),
          const PixelGapY(5),
          Semantics(
            label: w.ofTarget(total, target),
            excludeSemantics: true,
            child: PixelMeter(value: (total / math.max(1, target)).clamp(0, 1)),
          ),
          const PixelGapY(4),
          Facts([
            '${w.weekTarget} ${w.duration(target)}',
            w.toTarget(total, target),
          ]),
          const PixelGapY(12),
          _DayBars(
            label: w.logged,
            names: [
              for (var i = 0; i < 7; i++) w.weekdayShort(addDays(week, i)),
            ],
            minutes: daily,
            lit: lit,
            height: 64,
            onPressed: (day) => setState(() => pressed = (week, day)),
          ),
        ],
      ),
    );
  }
}

/// The week's entries, each day with its hours, its lines unfolding under it.
class _EntryDays extends StatelessWidget {
  const _EntryDays();

  @override
  Widget build(BuildContext context) {
    final text = context.kit.text(context), grid = context.grid;
    final c = context.crew.c, w = c.words;
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) return context.kit.empty(context, title: w.noEntries);
    return _On.bare(
      child: _Section(
        w.entries,
        child: PixelAccordion<DateTime>(
          expanded: c.openDays(week, all: !context.isPhone),
          onExpansionChanged: (days) => c.unfoldDays(week, days),
          children: [
            for (final (day, hours) in [
              for (final day in c.daysWorked(week))
                (
                  day,
                  KitText(
                    w.duration(c.dailyMinutes(week)[day.weekday - 1]),
                    style: text.small,
                  ),
                ),
            ])
              PixelDisclosure(
                value: day,
                title: largeText(context)
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [Text(w.dayHeading(day)), hours],
                      )
                    : Text(w.dayHeading(day)),
                trailing: largeText(context) ? null : hours,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final entry in entries.where((e) => e.date == day))
                      MergeSemantics(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: grid.art(3)),
                          child: LayoutBuilder(
                            builder: (context, box) => Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // On a short line the words, which name the
                                // project, have its room too.
                                if (grid.floor(box.maxWidth) /
                                        context.readersSize >=
                                    130) ...[
                                  _Emblem(entry.project, art: 16),
                                  const PixelGapX(5),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _set(w.text(entry.note), text.row),
                                      const PixelGapY(1),
                                      Facts([
                                        c.projectName(entry.project),
                                        w.timeRange(entry),
                                      ]),
                                    ],
                                  ),
                                ),
                                const PixelGapX(5),
                                _set(
                                  w.duration(entry.end - entry.start),
                                  text.small,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
