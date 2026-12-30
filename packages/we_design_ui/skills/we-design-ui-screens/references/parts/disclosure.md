# Disclosure: `WeDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`WeAccordion`](accordion.md) for several of them in a row.
- [`WePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`WeDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: The content.
- `Widget? leading`: What is before the title, such as an icon.
- `Widget? trailing`: What is after the title, before the arrow.
- `Object? value`: The value of the row in a `WeAccordion`.
- `bool? expanded`: Whether it is open; when null, it keeps this itself.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new value when it is opened or closed.
- `bool enabled = true`: Whether it can be used.
- `int? headingLevel`: The heading level of the title for a screen reader, from 1 to 6; null for a heading without one.
- `bool maintainState = false`: Whether the content keeps its state while it is closed.

Used with it: [`WeListGroup`](grouped-list.md).

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: WeListGroup(
        children: [
          WeDisclosure(
            title: Text('Pickup instructions'),
            child: Text('Collect your parcel at the front desk.'),
          ),
        ],
      ),
    ),
  );
}
```
