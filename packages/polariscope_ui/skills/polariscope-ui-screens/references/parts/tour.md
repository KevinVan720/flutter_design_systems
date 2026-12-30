# Tour: `PolariscopeTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`PolariscopeTooltip`](tooltip.md) for a hint that is always there.
- [`PolariscopePopover`](popover.md) for a note about one thing.

## How it is made

`PolariscopeTour(…)`

- `required List<PolariscopeTourStep> steps`: The stops: each a `PolariscopeTourStep` with a target key, a title and a body; a step without a target stands in the middle.
- `required int? step`: The step shown; null: no tour.
- `required ValueChanged<int?> onStepChanged`: Receives the next step, or null when the tour ends.
- `required Widget child`: The page the tour runs over.
- `VoidCallback? onFinish`: Called after the last step.
- `VoidCallback? onSkip`: Called when the tour is skipped.

## Its pieces

`PolariscopeTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the widget that the step is about; when null, the card is in the middle.
- `required Widget title`: The title.
- `Widget? body`: A text below the title.
- `String? semanticLabel`: What a screen reader reads for the step.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target that the card is on, when there is room.
- `bool targetInteractive = false`: Whether the target can be used during the step.

Used with it: [`PolariscopeButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
  Widget build(BuildContext context) => PolariscopeTour(
    steps: [
      PolariscopeTourStep(
        target: _search,
        title: const Text('Search'),
        body: const Text('Find any task by its words.'),
      ),
      PolariscopeTourStep(
        target: _add,
        title: const Text('New task'),
        body: const Text('Add a task to the list.'),
      ),
      const PolariscopeTourStep(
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
        PolariscopeButton(
          key: _search,
          onPressed: () {},
          child: const Text('Search'),
        ),
        PolariscopeButton(
          key: _add,
          onPressed: () {},
          child: const Text('New task'),
        ),
        PolariscopeButton.primary(
          onPressed: () => setState(() => _step = 0),
          child: const Text('Take the tour'),
        ),
      ],
    ),
  );
}
```
