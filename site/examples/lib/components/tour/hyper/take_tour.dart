import 'package:hyper_design_ui/hyper_design_ui.dart';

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
  Widget build(BuildContext context) => HyperTour(
    steps: [
      HyperTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      HyperTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const HyperTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        HyperButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        HyperButton(key: _add, onPressed: () {}, child: const Text('New task')),
        HyperButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
