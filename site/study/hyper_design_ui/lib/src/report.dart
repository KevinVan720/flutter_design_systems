part of '../stint_hyper_design.dart';

extension _Report on _WorkspaceState {
  /// The figures of a weekly review over the two charts behind them.
  Widget _report(double width) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: _gap,
    children: [
      StintColumns(
        minWidth: 200 * em,
        spacing: _gap,
        children: [for (final stat in _weekStats()) HyperCard(child: stat)],
      ),
      StintColumns(
        minWidth: 420 * em,
        spacing: _gap,
        children: [_hoursChart(), _estimateChart()],
      ),
    ],
  );

  List<Widget> _weekStats() {
    final (:total, :change, :average, :days) = c.weekReview;
    return [
      HyperStat(
        label: w.weekTotal,
        value: w.duration(total),
        change: change == 0 ? null : w.duration(change.abs()),
        trend: switch (change) {
          0 => null,
          > 0 => HyperStatTrend.up,
          _ => HyperStatTrend.down,
        },
        comparison: change == 0 ? null : w.weekBefore,
      ),
      HyperStat(
        label: w.averageDay,
        value: w.duration(average),
        comparison: w.overDays(days),
      ),
      // How many finished tasks held their estimate, once there is one.
      if (c.measuredTasks.length case final all when all > 0)
        HyperStat(
          label: w.withinEstimate,
          value: w.countOf(c.withinEstimate, all),
          comparison: w.finishedTasks,
        ),
    ];
  }

  Widget _hoursChart() {
    final hours = c.hoursGrid;
    return _Section(
      title: w.hoursWorked,
      child: HyperHeatmap(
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
          HyperScatterChart(
            semanticLabel: w.estimateAndActual,
            semanticSummary: c.estimateSpoken,
            formatX: (hours) => w.duration((hours * 60).round()),
            height: 230,
            series: [
              for (final s in c.estimateSeries)
                HyperChartSeries(
                  label: s.label,
                  points: [
                    for (final p in s.points)
                      if (p.y case final y?) HyperChartPoint(p.x / 60, y / 60),
                  ],
                ),
            ],
            valueFormat: w.hoursFormat,
          ),
      ],
    ),
  );
}
