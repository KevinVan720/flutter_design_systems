# Tour: `ApplianceTour`

A tour leads people through a screen, one part at a time.

**Use it** once, to introduce a new screen or feature.

**Use instead:**

- [`ApplianceTooltip`](tooltip.md) for a hint that is always there.
- [`AppliancePopover`](popover.md) for a note about one thing.

## How it is made

`ApplianceTour(…)`

- `required List<ApplianceTourStep> steps`: The steps in order, each a ApplianceTourStep: the key of the part it points at (none: a card in the middle of the screen, as the last word here), its title and its words, and a picture over the title if it has one.
- `required int? step`: The step shown; null: no tour.
- `required ValueChanged<int?> onStepChanged`: Called with the step to show next; null when the tour ends.
- `required Widget child`: The screen the tour walks.
- `VoidCallback? onFinish`: Called when Done ends the tour on its last step.
- `VoidCallback? onSkip`: Called when Skip or Escape ends the tour early.

## Its pieces

`ApplianceTourStep(…)`

- `GlobalKey<State<StatefulWidget>>? target`: The key of the part the step points at; null: no part.
- `required String title`: What the step is about: its card's title, and the name a screen reader hears with the step's place ("Search, Step 1 of 3").
- `required String body`: What the card says.
- `Widget? media`: A picture over the title; null: none.
- `RawPopoverSide side = RawPopoverSide.below`: The side of the target the card stands on; it flips to the other side when that one lacks room.
- `bool targetInteractive = false`: Whether the target takes pointers through the spotlight.

Used with it: [`ApplianceButton`](button.md).

## Take a quick tour

Start the tour. It points at Search, then at New task, and ends with a card of its own. Back returns a step, Skip or Escape ends the tour, and Done finishes it.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class TakeTour extends StatefulWidget {
  const TakeTour({super.key});

  @override
  State<TakeTour> createState() => _TakeTourState();
}

class _TakeTourState extends State<TakeTour> {
  final _search = GlobalKey();
  final _newTask = GlobalKey();
  int? _step;

  @override
  Widget build(BuildContext context) => ApplianceTour(
    steps: [
      ApplianceTourStep(
        target: _search,
        title: 'Search',
        body: 'Find any task by the words in it.',
      ),
      ApplianceTourStep(
        target: _newTask,
        title: 'New task',
        body: 'Add a task to today; it lands at the top of the list.',
      ),
      const ApplianceTourStep(
        title: 'All set',
        body: 'Take the tour again from Help at any time.',
      ),
    ],
    step: _step,
    onStepChanged: (step) => setState(() => _step = step),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 24,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ApplianceButton(
              key: _search,
              onPressed: () {},
              child: Text('Search'),
            ),
            ApplianceButton(
              key: _newTask,
              onPressed: () {},
              child: Text('New task'),
            ),
          ],
        ),
        ApplianceButton.filled(
          onPressed: () => setState(() => _step = 0),
          child: Text('Take a quick tour'),
        ),
      ],
    ),
  );
}
```
