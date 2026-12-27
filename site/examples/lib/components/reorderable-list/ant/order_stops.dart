import 'package:ant_design_ui/ant_design_ui.dart';

class OrderStops extends StatefulWidget {
  const OrderStops({super.key});

  @override
  State<OrderStops> createState() => _OrderStopsState();
}

class _OrderStopsState extends State<OrderStops> {
  final stops = ['Park', 'Market', 'Pier'];

  void move(int from, int to) {
    setState(() {
      final stop = stops.removeAt(from);
      stops.insert(to, stop);
    });
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AntReorderableList<String>(
          items: stops,
          labelOf: (stop) => stop,
          onReorder: move,
        ),
        const SizedBox(height: 12),
        AntButton(
          onPressed: () => move(0, 1),
          child: const Text('Move first down'),
        ),
      ],
    ),
  );
}
