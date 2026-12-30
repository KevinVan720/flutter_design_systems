import 'package:polariscope_ui/polariscope_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    PolariscopeStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: PolariscopeStatTrend.up,
      comparison: 'vs last month',
    ),
    PolariscopeStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: PolariscopeStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    PolariscopeStat(
      label: 'Focus time',
      value: '15h 45m',
      comparison: 'this week',
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: _stats,
              )
            : PolariscopeStatGroup(
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      for (final stat in _stats) Expanded(child: stat),
                    ],
                  ),
                ),
              ),
      ),
    ),
  );
}
