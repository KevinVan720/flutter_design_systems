import 'package:fluent2_design_ui/fluent2_design_ui.dart';

// Side by side the tiles are equally high and their numbers have one size.
// Where there is no room, they stand one under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    Fluent2Stat(
      label: Text('Revenue'),
      value: Text(r'$12,400'),
      delta: Fluent2StatDelta('+12%'),
      caption: Text('vs last month'),
      trend: [8.2, 9.1, 8.7, 10.4, 11.0, 12.4],
    ),
    Fluent2Stat(
      label: Text('Refunds'),
      value: Text('6'),
      // Fewer refunds are good news.
      delta: Fluent2StatDelta('-25%', up: false, good: true),
      caption: Text('vs last month'),
    ),
    Fluent2Stat(
      label: Text('Focus time this week'),
      value: Text('15.75'),
      unit: Text('h'),
      caption: Text('Goal 20 h'),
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
