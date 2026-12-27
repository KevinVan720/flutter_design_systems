import 'package:spectrum_ui/spectrum_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      SpectrumStat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: SpectrumStatTrend.up,
        comparison: 'vs last month',
      ),
      SpectrumStat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: SpectrumStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      SpectrumStat(
        label: 'Focus time',
        value: '15h 45m',
        comparison: 'this week',
      ),
    ],
  );
}
