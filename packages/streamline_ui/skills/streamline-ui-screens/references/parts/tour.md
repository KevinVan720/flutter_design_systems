# Tour: `StreamlineTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`StreamlineTooltip`](tooltip.md) for a hint that is always there.
- [`StreamlinePopover`](popover.md) for a note about one thing.

## How it is made

`StreamlineTour(…)`

- `required List<StreamlineTourStep> steps`: The stops: each a `StreamlineTourStep` with a target key, a title and a body; a step without a target stands in the middle.
- `required int? step`: The step shown; null: no tour.
- `required ValueChanged<int?> onStepChanged`: Receives the next step, or null when the tour ends.
- `required Widget child`: The page the tour runs over.
- `VoidCallback? onFinish`: Called after the last step.
- `VoidCallback? onSkip`: Called when the tour is skipped.

## Its pieces

`StreamlineTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it is about; null puts the card in the middle of the page.
- `required Widget title`: The title of the card.
- `Widget? body`: The text of the card.
- `String? semanticLabel`: The name of the step for a screen reader.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target the card stands on.
- `bool targetInteractive = false`: Whether the target can be used during the step.

Used with it: [`StreamlineButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
  Widget build(BuildContext context) => StreamlineTour(
    steps: [
      StreamlineTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      StreamlineTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const StreamlineTourStep(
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
        StreamlineButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        StreamlineButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        StreamlineButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
