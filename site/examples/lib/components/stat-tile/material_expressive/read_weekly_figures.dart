import 'package:material_expressive_ui/material_expressive_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static final _stats = [
    ExpressiveStat(
      label: const Text('Revenue'),
      value: 12400,
      format: (_) => r'$12,400',
      change: '12%',
      trend: ExpressiveTrend.up,
      supporting: const Text('vs last month'),
    ),
    ExpressiveStat(
      label: const Text('Refunds'),
      value: 310,
      format: (_) => r'$310',
      change: '25%',
      trend: ExpressiveTrend.down,
      increaseIsPositive: false,
      supporting: const Text('vs last month'),
    ),
    ExpressiveStat(
      label: const Text('Focus time'),
      value: 15.5,
      fractionDigits: 1,
      unit: ' h',
      supporting: const Text('this week'),
    ),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 520
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: _stats,
              )
            : RawStatGroup(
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
