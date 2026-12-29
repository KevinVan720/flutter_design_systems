# Tour: `BacklitTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`BacklitTooltip`](tooltip.md) for a hint that is always there.
- [`BacklitPopover`](popover.md) for a note about one thing.

## How it is made

`BacklitTour(…)`

- `required List<BacklitTourStep> steps`: The stops: each a `BacklitTourStep` with a target key, a title and a body; a step without a target stands in the middle.
- `required int? step`: The step shown; null: no tour.
- `required ValueChanged<int?> onStepChanged`: Receives the next step, or null when the tour ends.
- `VoidCallback? onFinish`: Called after the last step.
- `VoidCallback? onSkip`: Called when the tour is skipped.
- `required Widget child`: The page the tour runs over.

## Its pieces

`BacklitTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the part it is about; null puts the card in the middle.
- `required Widget title`: The card's heading.
- `Widget? body`: More words.
- `String? semanticLabel`: What a screen reader says for it.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the part the card stands on, where there is room.
- `bool targetInteractive = false`: Whether the part can be used during the stop.

Used with it: [`BacklitButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
  Widget build(BuildContext context) => BacklitTour(
    steps: [
      BacklitTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      BacklitTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const BacklitTourStep(
        title: Text('All set'),
        body: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            BacklitButton(
              key: _search,
              onPressed: () {},
              child: const Text('Search'),
            ),
            BacklitButton(
              key: _add,
              onPressed: () {},
              child: const Text('New task'),
            ),
          ],
        ),
        const SizedBox(height: 44),
        BacklitButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
