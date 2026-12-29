import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

class TrackSpending extends StatefulWidget {
  const TrackSpending({super.key});

  @override
  State<TrackSpending> createState() => _TrackSpendingState();
}

class _TrackSpendingState extends State<TrackSpending> {
  bool alternate = false;

  String get period => alternate ? 'February' : 'January';

  List<double?> get totals =>
      alternate ? const [24, 42, 68, 96] : const [12, 34, 55, 80];

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('$period · cumulative spending'),
          ),
          // Room for the callout over a picked value, 10 above the plot.
          const Padding(
            padding: EdgeInsets.only(top: 4, bottom: 10),
            child: Opacity(
              opacity: 0,
              child: GlassChartCallout(title: '', value: ''),
            ),
          ),
          SizedBox(
            height: 160,
            child: GlassLineChart(
              showArea: true,
              categories: const ['1', '2', '3', '4'],
              series: [GlassChartSeries(label: 'Spent', values: totals)],
              semanticLabel: '$period cumulative spending',
            ),
          ),
          const SizedBox(height: 12),
          GlassButton(
            onPressed: () => setState(() => alternate = !alternate),
            child: Text(alternate ? 'Show January' : 'Show February'),
          ),
        ],
      ),
    ),
  );
}
