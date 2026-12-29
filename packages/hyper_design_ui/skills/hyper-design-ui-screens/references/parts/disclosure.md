# Disclosure: `HyperDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`HyperAccordion`](accordion.md) for several of them in a row.
- [`HyperPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`HyperDisclosure(…)`

- `required Widget title`: The heading, usually a `Text`.
- `required Widget child`: The content that shows when it is open.
- `Widget? leading`: An icon before the heading.
- `Widget? trailing`: A count or a status after the heading.
- `Object? value`: Identifies the section inside a `HyperAccordion`.
- `bool? expanded`: Whether it is open, when your code keeps that. Null lets the disclosure keep it.
- `bool initiallyExpanded = false`: Whether it is open at first.
- `ValueChanged<bool>? onExpansionChanged`: Called with true when it opens and false when it closes.
- `bool enabled = true`: Whether the heading can be pressed.
- `int? headingLevel`: The level of the heading for a screen reader, from 1 to 6.
- `bool maintainState = false`: Whether the content keeps its state while it is closed.

Used with it: [`HyperListGroup`](grouped-list.md).

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: HyperListGroup(
        children: [
          HyperDisclosure(
            title: Text('Pickup instructions'),
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}
```
