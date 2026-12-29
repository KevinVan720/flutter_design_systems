# Tour: `WeTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`WeTooltip`](tooltip.md) for a hint that is always there.
- [`WePopover`](popover.md) for a note about one thing.

## How it is made

`WeTour(…)`

- `required List<WeTourStep> steps`: The stops, in order.
- `required int? step`: The stop that is shown; null when no tour runs.
- `required ValueChanged<int?> onStepChanged`: Called with the next stop, or null when the tour ends.
- `VoidCallback? onFinish`: Called when Done is pressed on the last stop.
- `VoidCallback? onSkip`: Called when Skip is pressed.
- `required Widget child`: The page.

## Its pieces

`WeTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the part it is about; null puts the card in the middle.
- `required Widget title`: The card's heading.
- `Widget? body`: More words.
- `String? semanticLabel`: What a screen reader says for it.
- `WeSide side = WeSide.below`: The side of the part the card stands on, where there is room.
- `bool targetInteractive = false`: Whether the part can be used during the stop.

Used with it: [`WeButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
  Widget build(BuildContext context) => WeTour(
    steps: [
      WeTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      WeTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const WeTourStep(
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
            WeButton(
              key: _search,
              onPressed: () {},
              child: const Text('Search'),
            ),
            WeButton(
              key: _add,
              onPressed: () {},
              child: const Text('New task'),
            ),
          ],
        ),
        const SizedBox(height: 44),
        WeButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
