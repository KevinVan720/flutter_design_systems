part of '../stint_northern_lights.dart';

extension _Time on _WorkspaceState {
  Widget time() => screen(
    w.time,
    actions: [
      command,
      if (phone)
        AuroraIconButton(
          icon: const AuroraIcon(AuroraIcons.add),
          semanticLabel: w.addEntry,
          onPressed: addTime,
        )
      else
        AuroraButton(
          icon: const AuroraIcon(AuroraIcons.add),
          onPressed: addTime,
          child: Text(w.addEntry),
        ),
    ],
    (width) {
      final wide = width >= 760 * em;
      final tabs = AuroraTabBar(
        semanticLabel: w.time,
        tabs: [
          for (final v in TimeView.values) AuroraTab(label: w.timeView(v)),
        ],
        selectedIndex: c.timeView.index,
        onChanged: (i) => c.showTime(TimeView.values[i]),
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (wide)
            Row(
              children: [
                Expanded(child: tabs),
                const SizedBox(width: 16),
                SizedBox(width: 300, child: _weekSwitch()),
              ],
            )
          else ...[
            tabs,
            const SizedBox(height: 10),
            _weekSwitch(),
          ],
          const SizedBox(height: 14),
          dataBody(
            () => switch (c.timeView) {
              TimeView.report => _report(width, wide: wide),
              TimeView.timesheet when wide => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _gap,
                children: [
                  Expanded(flex: 2, child: _logged()),
                  Expanded(flex: 3, child: _entryDays(all: true)),
                ],
              ),
              TimeView.timesheet => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: _gap,
                children: [_logged(), _entryDays(all: false)],
              ),
            },
          ),
        ],
      );
    },
  );

  Widget _weekSwitch() {
    final range = w.weekRange(c.week);
    return Row(
      children: [
        AuroraIconButton.plain(
          icon: const AuroraIcon(AuroraIcons.back),
          semanticLabel: w.previousWeek,
          onPressed: () => c.shiftWeek(-1),
        ),
        Expanded(
          child: Semantics(
            label: range,
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (ctx, box) {
                final style = theme.textTheme.body;
                return Text(
                  textWidth(ctx, range, style) <= box.maxWidth
                      ? range
                      : w.weekRange(c.week, compact: true),
                  style: style,
                  textAlign: TextAlign.center,
                );
              },
            ),
          ),
        ),
        AuroraIconButton.plain(
          icon: const AuroraIcon(AuroraIcons.forward),
          semanticLabel: w.nextWeek,
          onPressed: () => c.shiftWeek(1),
        ),
      ],
    );
  }

  /// The week's hours on the way to their target, and its days.
  Widget _logged() {
    final week = c.week, total = c.totalMinutes(c.week);
    final target = c.settings.weekTarget;
    final colors = theme.colors, type = theme.textTheme;
    return _Section(
      title: w.logged,
      aside: w.ofTarget(total, target),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              w.duration(total),
              maxLines: 1,
              style: type.display.copyWith(
                fontSize: 48,
                height: 1.1,
                color: total == 0 ? colors.inkMuted : colors.ink,
                // It stands alone, on the edge of the words over it.
                fontFeatures: const [FontFeature('tnum', 0)],
              ),
            ),
          ),
          const SizedBox(height: 14),
          AuroraProgressBar(
            value: target == 0 ? 1 : math.min(1, total / target),
            semanticLabel: w.weekTotal,
          ),
          const SizedBox(height: 8),
          Text(w.toTarget(total, target), style: type.secondary),
          // An empty week has nothing to chart; the days beside it say so.
          if (c.entriesFor(week).isNotEmpty) ...[
            const SizedBox(height: 26),
            _WeekChart(
              words: w,
              daily: c.dailyMinutes(week),
              week: week,
              height: 168,
            ),
          ],
        ],
      ),
    );
  }

  /// The week's entries, a fold for each day worked.
  Widget _entryDays({required bool all}) {
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) {
      return AuroraStatusView(
        icon: AuroraIcons.clock,
        title: Text(w.noEntries),
      );
    }
    String logged(DateTime day) =>
        w.duration(c.dailyMinutes(week)[day.weekday - 1]);
    return AuroraAccordion<DateTime>(
      expanded: c.openDays(week, all: all),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          AuroraDisclosure(
            value: day,
            // Large text gives a day's length its own line.
            title: Text(
              large
                  ? '${w.dayHeading(day)}\n${logged(day)}'
                  : w.dayHeading(day),
            ),
            trailing: large
                ? null
                : Text(
                    logged(day),
                    style: theme.textTheme.secondary.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  AuroraListTile(
                    // Under the day's own words and its hours.
                    style: AuroraStyle(
                      padding: WidgetStatePropertyAll(
                        EdgeInsetsDirectional.fromSTEB(0, 7, large ? 0 : 28, 7),
                      ),
                    ),
                    title: Text(w.text(e.note)),
                    subtitle: Text(
                      '${w.timeRange(e)}${w.dot}${c.projectName(e.project)}'
                      '${large ? '\n${w.duration(e.end - e.start)}' : ''}',
                    ),
                    trailing: large ? null : Text(w.duration(e.end - e.start)),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> addTime() async {
    final entry = GlobalKey<_EntryFormState>();
    final saved = await raise<bool>(
      title: w.addEntry,
      builder: (_) => _EntryForm(c, key: entry),
      actions: (close) => [
        AuroraButton.primary(
          onPressed: () {
            if (entry.currentState?.add() ?? false) close(true);
          },
          child: Text(w.addEntry),
        ),
      ],
    );
    if (saved == true && mounted) showAuroraToast(context, Text(w.entrySaved));
  }
}

class _EntryForm extends StatefulWidget {
  const _EntryForm(this.model, {super.key});
  final StintController model;
  @override
  State<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<_EntryForm> {
  late final d = EntryDraft(
    widget.model.week == mondayOf(studyToday) ? studyToday : widget.model.week,
  );

  @override
  void dispose() {
    d.dispose();
    super.dispose();
  }

  /// Adds the entry when it is whole; else its errors show.
  bool add() => widget.model.addEntry(d);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: d,
    builder: (ctx, _) {
      final c = widget.model, w = c.words;
      final errors = d.submitted ? d.errors(w) : const <String, String>{};
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          AuroraDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          AuroraTimeField(
            labelText: w.ends,
            value: AuroraTimeOfDay(hour: d.end ~/ 60, minute: d.end % 60),
            errorText: errors['end'],
            onChanged: (v) {
              if (v != null) d.update(() => d.end = v.hour * 60 + v.minute);
            },
          ),
          AuroraSelect<String>(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                AuroraSelectItem(value: p.id, label: w.text(p.name)),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          AuroraTextField(
            labelText: w.note,
            hintText: w.noteHint,
            errorText: errors['note'],
            onChanged: (v) => d.update(() => d.note = v),
          ),
        ],
      );
    },
  );
}
