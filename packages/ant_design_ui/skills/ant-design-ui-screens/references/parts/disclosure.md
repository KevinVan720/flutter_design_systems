# Disclosure: `AntCollapse`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`AntPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`AntCollapse<T>(…)`

- `required List<AntCollapsePanel<T>> panels`: The panels.
- `Set<T>? expanded`: The open ones; its own state when null.
- `Set<T> initiallyExpanded = const {}`: The ones open at first, where `expanded` is null.
- `ValueChanged<Set<T>>? onExpansionChanged`: Called with the ones that are to be open.
- `bool accordion = false`: Whether one closes when another opens.
- `bool bordered = true`: Whether a line is round it and each open panel is white.
- `bool ghost = false`: Whether it has no ground and no lines at all.
- `bool arrowAtEnd = false`: Whether the arrow stands at the title's end; on a phone it always does.
- `AntSize size = AntSize.middle`: How large it is on a computer.
- `int? headingLevel`: The titles' level among the page's headings.

## Its pieces

`AntCollapsePanel<T>(…)`

- `required T value`: What the collapse calls it.
- `required Widget title`: Its title.
- `required Widget child`: What it opens.
- `Widget? extra`: What stands at the title's end, with a press of its own.
- `bool enabled = true`: Whether it can be opened and closed.
- `bool maintainState = false`: Whether `child` keeps its state while it is closed.

`AntSize`: `small`, `middle`, `large`

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: AntCollapse<String>(
        ghost: true,
        panels: [
          AntCollapsePanel(
            value: 'pickup',
            title: Text('Pickup instructions'),
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}
```
