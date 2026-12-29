# Tour: `PixelTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`PixelTooltip`](tooltip.md) for a hint that is always there.
- [`PixelPopover`](popover.md) for a note about one thing.

## How it is made

`PixelTour(…)`

- `required List<PixelTourStep> steps`: The steps, `PixelTourStep`s in order: each a `target` (a GlobalKey on the part it points at), a `title`, a `body` and a `side`. The last has no target: its card stands in the middle of the screen.
- `required int? step`: The step showing, or null while the tour is off.
- `required ValueChanged<int?> onStepChanged`: Called with the next step, or null when the tour ends.
- `required Widget child`: The screen it walks over.
- `VoidCallback? onFinish`: Heard when the last step's Done is pressed.
- `VoidCallback? onSkip`: Heard when Skip or Escape ends it.

## Its pieces

`PixelTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget it points at; null, none: the card stands in the middle of the dithered screen.
- `required Widget title`: The card's title.
- `Widget? body`: The card's words.
- `String? semanticLabel`: What a screen reader calls the step; null, its title's text.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target the card takes, the other where there is no room.
- `bool targetInteractive = false`: Whether a press reaches the target through the spotlight.

Used with it: [`PixelButton`](button.md), [`PixelGrid`](drawn-in-pixels.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
  Widget build(BuildContext context) {
    final gap = PixelGrid.of(context).art(6);
    return PixelTour(
      steps: [
        PixelTourStep(
          target: _search,
          title: const Text('Search'),
          body: const Text('Find any task by its words.'),
        ),
        PixelTourStep(
          target: _add,
          title: const Text('New task'),
          body: const Text('Add a task to the list.'),
        ),
        const PixelTourStep(
          title: Text('All set'),
          body: Text('Take the tour again from Help.'),
        ),
      ],
      step: _step,
      onStepChanged: (step) => setState(() => _step = step),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          PixelButton(
            key: _search,
            onPressed: () {},
            child: const Text('Search'),
          ),
          PixelButton(
            key: _add,
            onPressed: () {},
            child: const Text('New task'),
          ),
          PixelButton.primary(
            onPressed: () => setState(() => _step = 0),
            child: const Text('Take the tour'),
          ),
        ],
      ),
    );
  }
}
```
