# Tour: `OneTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`OneTooltip`](tooltip.md) for a hint that is always there.
- [`OnePopover`](popover.md) for a note about one thing.

## How it is made

`OneTour(…)`

- `required List<OneTourStep> steps`: The steps. Each `OneTourStep` has a title, a text and the key of the widget it explains. Without a key it shows in the middle of the screen.
- `required int? step`: The current step. Null hides the tour.
- `required ValueChanged<int?> onStepChanged`: Called with the next step, or null when the tour ends.
- `VoidCallback? onFinish`: Called after the last step.
- `VoidCallback? onSkip`: Called when someone skips the tour.
- `required Widget child`: The page the tour explains.

## Its pieces

`OneTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the part it is about; null puts the card in the middle.
- `required Widget title`: The card's heading.
- `Widget? body`: More words.
- `String? semanticLabel`: What a screen reader says for it.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the part the card stands on, where there is room.
- `bool targetInteractive = false`: Whether the part can be used during the stop.

Used with it: [`OneButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
  Widget build(BuildContext context) => OneTour(
    steps: [
      OneTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      OneTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const OneTourStep(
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
        OneButton(key: _search, onPressed: () {}, child: const Text('Search')),
        OneButton(key: _add, onPressed: () {}, child: const Text('New task')),
        OneButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
