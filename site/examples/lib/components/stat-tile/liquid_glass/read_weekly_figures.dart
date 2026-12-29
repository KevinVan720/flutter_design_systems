import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _tiles = [
    GlassStat(
      label: 'Revenue',
      value: r'$12,400',
      change: '12%',
      trend: RawStatTrend.up,
      comparison: 'vs last month',
    ),
    GlassStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: RawStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    GlassStat(label: 'Focus time', value: '15h 45m', footnote: 'this week'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: LayoutBuilder(
        // Side by side where the figures fit, on one baseline even where a name wraps; else one under another.
        builder: (context, box) => box.maxWidth < 520
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: _tiles,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: 16,
                children: [for (final tile in _tiles) Expanded(child: tile)],
              ),
      ),
    ),
  );
}
