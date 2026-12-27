import 'package:ant_design_ui/ant_design_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});
  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _add = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => AntTour(
    steps: [
      AntTourStep(
        target: _search,
        title: const Text('Search'),
        description: const Text('Find any task by its words.'),
      ),
      AntTourStep(
        target: _add,
        title: const Text('New task'),
        description: const Text('Add a task to the list.'),
      ),
      const AntTourStep(
        title: Text('All set'),
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AntButton(key: _search, onPressed: () {}, child: const Text('Search')),
        AntButton(key: _add, onPressed: () {}, child: const Text('New task')),
        AntButton(
          type: AntButtonType.primary,
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
