# Tour: `RetroDesktopTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`RetroDesktopTooltip`](tooltip.md) for a hint that is always there.
- [`RetroDesktopPopover`](popover.md) for a note about one thing.

## How it is made

`RetroDesktopTour(…)`

- `required List<RetroDesktopTourStep> steps`: The steps, `RetroDesktopTourStep`s in order: each a `target` (a GlobalKey on the part it points at; none for a card of its own), a `title`, a `description` and a `side`.
- `required int? step`: The step showing, or null while the tour is off.
- `required ValueChanged<int?> onStepChanged`: Called with the next step, or null when the tour ends.
- `VoidCallback? onFinish`: Called when Done on the last step ends the tour.
- `VoidCallback? onSkip`: Called when Skip or Escape ends the tour.
- `double width = 320`: The card's greatest width.
- `required Widget child`: The screen the tour is of.

## Its pieces

`RetroDesktopTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget the step points at.
- `required String title`: What the step is about, in a few words; a screen reader hears it with the step's place ("Search, Step 1 of 3").
- `Widget? description`: What to know about it.
- `Widget? media`: A picture over the words.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target the card takes where there is room; it takes the other where there is not.
- `bool targetInteractive = false`: Whether the target takes presses through the dim, to be tried while the step shows.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
  Widget build(BuildContext context) => RetroDesktopTour(
    steps: [
      RetroDesktopTourStep(
        target: _search,
        title: 'Search',
        description: const Text('Find any task by its words.'),
      ),
      RetroDesktopTourStep(
        target: _add,
        title: 'New task',
        description: const Text('Add a task to the list.'),
      ),
      const RetroDesktopTourStep(
        title: 'All set',
        description: Text('Take the tour again from Help.'),
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: RetroDesktopSurface(
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          RetroDesktopButton(
            const Text('Search'),
            key: _search,
            onPressed: () {},
          ),
          RetroDesktopButton(
            const Text('New task'),
            key: _add,
            onPressed: () {},
          ),
          RetroDesktopButton(
            const Text('Take the tour'),
            isDefaultAction: true,
            onPressed: () => setState(() => _step = 0),
          ),
        ],
      ),
    ),
  );
}
```
