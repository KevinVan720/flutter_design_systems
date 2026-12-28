import 'package:we_design_ui/we_design_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    WeStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: WeStatTrend.up,
      comparison: 'vs last month',
    ),
    WeStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: WeStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    WeStat(label: 'Focus time', value: '15h 45m', comparison: 'this week'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: LayoutBuilder(
        // A row of tiles where they fit, else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 28,
                children: _tiles,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [for (final tile in _tiles) Expanded(child: tile)],
              ),
      ),
    ),
  );
}
