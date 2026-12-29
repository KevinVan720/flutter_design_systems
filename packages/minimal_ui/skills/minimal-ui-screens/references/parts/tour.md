# Tour: `MinimalTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`MinimalTooltip`](tooltip.md) for a hint that is always there.
- [`MinimalPopover`](popover.md) for a note about one thing.

## How it is made

`MinimalTour(…)`

- `required List<MinimalTourStep> steps`: The steps, `MinimalTourStep`s in order: each a `target` (a GlobalKey on the part it points at; none for a card of its own), a `title`, a `description` and a `side`.
- `required int? step`: The step showing, or null while the tour is off.
- `required ValueChanged<int?> onStepChanged`: Called with the next step, or null when the tour ends.
- `VoidCallback? onFinish`: Called when Done on the last step ends the tour.
- `VoidCallback? onSkip`: Called when Skip or Escape ends the tour.
- `double width = 320`: The card's greatest width.
- `required Widget child`: The screen the tour is of.

## Its pieces

`MinimalButtonVariant`: `primary`, `secondary`, `ghost`, `destructive`

`MinimalTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget the step points at.
- `required String title`: What the step is about, in a few words; a screen reader hears it with the step's place ("Search, Step 1 of 3").
- `Widget? description`: What to know about it.
- `Widget? media`: A picture over the words.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target the card takes where there is room; it takes the other where there is not.
- `bool targetInteractive = false`: Whether the target takes presses through the dim, to be tried while the step shows.

Used with it: [`MinimalButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
  Widget build(BuildContext context) => MinimalTour(
    steps: [
      MinimalTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      MinimalTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const MinimalTourStep(
        title: 'All set',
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
        MinimalButton(
          key: _search,
          variant: MinimalButtonVariant.secondary,
          onPressed: () {},
          child: const Text('Search'),
        ),
        MinimalButton(
          key: _add,
          variant: MinimalButtonVariant.secondary,
          onPressed: () {},
          child: const Text('New task'),
        ),
        MinimalButton(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
