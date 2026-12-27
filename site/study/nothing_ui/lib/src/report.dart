part of '../stint_nothing.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them.
  Widget _report(double width, {required bool wide}) {
    // Side by side, the squares are as tall as the marks beside them.
    final hours = _hoursChart(
      cell: wide && c.measuredTasks.isNotEmpty ? 37 : 28,
    );
    final estimates = _estimateChart();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: _gap,
      children: [
        StintColumns(
          minWidth: 200 * em,
          // Two cards share a phone's line until the text is large.
          pairWidth: em < 1.5 ? 100 : 160,
          spacing: _gap,
          children: [for (final stat in _weekStats()) NothingCard(child: stat)],
        ),
        if (wide)
          StintColumns(minWidth: 0, spacing: _gap, children: [hours, estimates])
        else ...[
          hours,
          estimates,
        ],
      ],
    );
  }

  List<Widget> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      NothingStat(
        label: w.weekTotal,
        value: w.duration(total),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => NothingStatTrend.up,
          _ => NothingStatTrend.down,
        },
        comparison: change == 0 ? null : w.weekBefore,
      ),
      NothingStat(
        label: w.averageDay,
        value: w.duration(average),
        comparison: w.overDays(days),
      ),
      // How many finished tasks held their estimate, once there is one.
      if (c.measuredTasks.length case final all when all > 0)
        NothingStat(
          label: w.withinEstimate,
          value: w.countOf(c.withinEstimate, all),
          comparison: w.finishedTasks,
        ),
    ];
  }

  Widget _hoursChart({required double cell}) {
    final hours = c.hoursGrid;
    return _Section(
      title: w.hoursWorked,
      child: NothingHeatmap(
        semanticLabel: w.hoursWorked,
        semanticSummary: c.hoursSpoken,
        cellHeight: cell,
        values: hours.minutes,
        min: 0,
        max: 60,
        rowLabels: hours.days,
        columnLabels: hours.hours,
        valueFormat: w.minutesFormat,
      ),
    );
  }

  Widget _estimateChart() => _Section(
    title: w.estimateAndActual,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          c.measuredTasks.isEmpty ? w.noMeasuredTasks : w.estimateAndActualHelp,
          style: theme.textTheme.secondary,
        ),
        if (c.measuredTasks.isNotEmpty)
          NothingScatterChart(
            semanticLabel: w.estimateAndActual,
            semanticSummary: c.estimateSpoken,
            formatX: (hours) => w.duration((hours * 60).round()),
            height: 230,
            series: [
              for (final s in c.estimateSeries)
                NothingChartSeries(
                  label: s.label,
                  points: [
                    for (final p in s.points)
                      if (p.y case final y?)
                        NothingChartPoint(p.x / 60, y / 60),
                  ],
                ),
            ],
            valueFormat: w.hoursFormat,
          ),
      ],
    ),
  );
}
