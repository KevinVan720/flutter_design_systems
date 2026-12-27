part of '../stint_hyper_design.dart';

extension _Time on _WorkspaceState {
  Widget time() => screen(
    title: w.time,
    actions: [
      HyperTooltip(
        message: w.addEntry,
        child: HyperIconButton.plain(
          icon: const HyperIcon(HyperIcons.timer),
          semanticLabel: w.addEntry,
          onPressed: addTime,
        ),
      ),
    ],
    slivers: (width) => [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _reading),
                child: Column(
                  children: [
                    HyperSegmentedButton<TimeView>(
                      semanticLabel: w.time,
                      expanded: true,
                      segments: [
                        for (final view in TimeView.values)
                          HyperSegment(value: view, label: w.timeView(view)),
                      ],
                      value: c.timeView,
                      onChanged: c.showTime,
                    ),
                    const SizedBox(height: 8),
                    _weekSwitch(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            dataBody(
              () => switch (c.timeView) {
                TimeView.report => _report(width),
                TimeView.timesheet when width >= 760 * em => Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: _gap,
                  children: [
                    Expanded(child: _logged()),
                    Expanded(child: _entryDays(all: true)),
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
        ),
      ),
    ],
  );

  Widget _weekSwitch() {
    final range = w.weekRange(c.week);
    return Row(
      children: [
        HyperIconButton.plain(
          icon: const HyperIcon(HyperIcons.back),
          semanticLabel: w.previousWeek,
          onPressed: () => c.shiftWeek(-1),
        ),
        Expanded(
          child: Semantics(
            label: range,
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (ctx, box) {
                final style = theme.textTheme.bodyStrong;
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
        HyperIconButton.plain(
          icon: const HyperIcon(HyperIcons.forward),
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
    return HyperCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(w.logged, style: type.secondary),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                w.duration(total),
                maxLines: 1,
                style: type.largeTitle.copyWith(
                  color: total == 0 ? colors.inkFaint : colors.ink,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          HyperProgressBar(
            value: target == 0 ? 1 : math.min(1, total / target),
            semanticLabel: w.weekTotal,
          ),
          const SizedBox(height: 7),
          Text(w.toTarget(total, target), style: type.secondary),
          // An empty week has nothing to draw; the days beside it say so.
          if (c.entriesFor(week).isNotEmpty) ...[
            const SizedBox(height: 22),
            _weekBars(week),
          ],
        ],
      ),
    );
  }

  /// The week's entries, a row that folds out for each day worked.
  Widget _entryDays({required bool all}) {
    final week = c.week, entries = c.entriesFor(week);
    if (entries.isEmpty) {
      return HyperStatusView(icon: HyperIcons.clock, title: Text(w.noEntries));
    }
    String logged(DateTime day) =>
        w.duration(c.dailyMinutes(week)[day.weekday - 1]);
    return HyperAccordion<DateTime>(
      expanded: c.openDays(week, all: all),
      onExpansionChanged: (days) => c.unfoldDays(week, days),
      children: [
        for (final day in c.daysWorked(week))
          HyperDisclosure(
            value: day,
            // Large text gives a day's length its own line.
            title: Text(
              large
                  ? '${w.dayHeading(day)}\n${logged(day)}'
                  : w.dayHeading(day),
            ),
            trailing: large
                ? null
                : Text(logged(day), style: theme.textTheme.secondary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in entries.where((e) => e.date == day))
                  HyperListTile(
                    // Under the day's own words and its hours.
                    style: HyperStyle(
                      minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
                      padding: WidgetStatePropertyAll(
                        EdgeInsetsDirectional.fromSTEB(0, 5, large ? 0 : 26, 5),
                      ),
                    ),
                    title: Text(w.text(e.note), style: theme.textTheme.reading),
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
    final saved = await raise(
      title: w.addEntry,
      builder: (_) => _EntryForm(c, key: entry),
      action: w.addEntry,
      onAction: () => entry.currentState?.add() ?? false,
    );
    if (saved == true && mounted) showHyperToast(context, Text(w.entrySaved));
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
        spacing: _gap,
        children: [
          HyperDateTimePicker(
            labelText: w.starts,
            value: d.startsAt,
            firstDate: DateTime(2020),
            lastDate: DateTime(2040, 12, 31),
            currentDate: studyToday,
            errorText: errors['start'],
            onChanged: d.setStart,
          ),
          HyperTimeField(
            labelText: w.ends,
            value: HyperTimeOfDay(hour: d.end ~/ 60, minute: d.end % 60),
            errorText: errors['end'],
            onChanged: (v) {
              if (v != null) d.update(() => d.end = v.hour * 60 + v.minute);
            },
          ),
          HyperSelect<String>(
            labelText: w.project,
            value: d.project,
            items: [
              for (final p in projects)
                HyperSelectItem(value: p.id, label: w.text(p.name)),
            ],
            onChanged: (v) => d.update(() => d.project = v),
          ),
          HyperTextField(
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
