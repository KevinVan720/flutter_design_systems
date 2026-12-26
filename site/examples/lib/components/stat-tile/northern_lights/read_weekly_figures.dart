import 'package:northern_lights_ui/northern_lights_ui.dart';

// Beside each other while they have room, else under each other.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  @override
  Widget build(BuildContext context) => const Wrap(
    spacing: 40,
    runSpacing: 20,
    children: [
      AuroraStat(
        label: 'Revenue',
        value: r'$12,400',
        change: '12%',
        trend: AuroraStatTrend.up,
        comparison: 'vs last month',
      ),
      AuroraStat(
        label: 'Refunds',
        value: r'$310',
        change: '25%',
        trend: AuroraStatTrend.down,
        increaseIsPositive: false,
        comparison: 'vs last month',
      ),
      AuroraStat(
        label: 'Focus time',
        value: '15h 45m',
        comparison: 'this week',
      ),
    ],
  );
}
