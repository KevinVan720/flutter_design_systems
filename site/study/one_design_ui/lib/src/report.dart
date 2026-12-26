part of '../stint_one_design.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them.
  Widget _report(double width) {
    // On a phone two figures stand beside each other, and the third over the
    // chart it is about.
    final beside = width >= 3 * 200 * em;
    final held = _heldEstimate();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        StintColumns(
          minWidth: beside ? 200 * em : 150 * em,
          spacing: beside ? _gap : 12,
          children: [
            for (final stat in [..._weekStats(), if (beside) ?held])
              OneCard(child: stat),
          ],
        ),
        StintColumns(
          minWidth: 420 * em,
          spacing: _gap,
          children: [_hoursChart(), _estimateChart(beside ? null : held)],
        ),
      ],
    );
  }

  List<Widget> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      OneStat(
        label: w.weekTotal,
        value: w.duration(total),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => OneStatTrend.up,
          _ => OneStatTrend.down,
        },
        comparison: change == 0 ? null : w.weekBefore,
      ),
      OneStat(
        label: w.averageDay,
        value: w.duration(average),
        comparison: w.overDays(days),
      ),
    ];
  }

  // How many finished tasks held their estimate, once there is one.
  Widget? _heldEstimate() => switch (c.measuredTasks.length) {
    0 => null,
    final all => OneStat(
      label: w.withinEstimate,
      value: w.countOf(c.withinEstimate, all),
      comparison: w.finishedTasks,
    ),
  };

  Widget _hoursChart() {
    final hours = c.hoursGrid;
    return _Section(
      title: w.hoursWorked,
      child: OneHeatmap(
        semanticLabel: w.hoursWorked,
        semanticSummary: c.hoursSpoken,
        cellHeight: 30,
        values: hours.minutes,
        min: 0,
        max: 60,
        rowLabels: hours.days,
        columnLabels: hours.hours,
        valueFormat: w.minutesFormat,
      ),
    );
  }

  Widget _estimateChart(Widget? held) => _Section(
    title: w.estimateAndActual,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        ?held,
        Text(
          c.measuredTasks.isEmpty ? w.noMeasuredTasks : w.estimateAndActualHelp,
          style: theme.textTheme.secondary,
        ),
        if (c.measuredTasks.isNotEmpty)
          OneScatterChart(
            semanticLabel: w.estimateAndActual,
            semanticSummary: c.estimateSpoken,
            formatX: (hours) => w.duration((hours * 60).round()),
            height: 230,
            series: [
              for (final s in c.estimateSeries)
                OneChartSeries(
                  label: s.label,
                  points: [
                    for (final p in s.points)
                      if (p.y case final y?) OneChartPoint(p.x / 60, y / 60),
                  ],
                ),
            ],
            valueFormat: w.hoursFormat,
          ),
      ],
    ),
  );
}
