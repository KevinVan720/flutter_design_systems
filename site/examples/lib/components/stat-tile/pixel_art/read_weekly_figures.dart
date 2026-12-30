import 'package:pixel_art_ui/pixel_art_ui.dart';

// Side by side the tiles are equally high. Pixel's digits are wide: short
// numbers keep one size there. Where there is no room, the tiles stand one
// under another.
class ReadWeeklyFigures extends StatelessWidget {
  const ReadWeeklyFigures({super.key});

  static const _stats = [
    PixelStat(
      label: 'Revenue',
      value: r'$12k',
      change: '12%',
      trend: PixelStatTrend.up,
      comparison: 'vs last month',
    ),
    PixelStat(
      label: 'Refunds',
      value: r'$310',
      change: '25%',
      trend: PixelStatTrend.down,
      increaseIsPositive: false,
      comparison: 'vs last month',
    ),
    PixelStat(label: 'Focus time', value: '15h', comparison: 'this week'),
  ];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: LayoutBuilder(
        builder: (context, box) => box.maxWidth < 640
            ? const Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: _stats,
              )
            : IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [for (final stat in _stats) Expanded(child: stat)],
                ),
              ),
      ),
    ),
  );
}
