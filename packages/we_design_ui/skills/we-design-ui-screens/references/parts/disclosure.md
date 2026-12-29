# Disclosure: `WeDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`WeAccordion`](accordion.md) for several of them in a row.
- [`WePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`WeDisclosure(…)`

- `required Widget title`: The row's words.
- `required Widget child`: What it opens.
- `Widget? leading`: What stands before the words.
- `Widget? trailing`: What stands after them, before the arrow.
- `Object? value`: What the accordion round it calls it.
- `bool? expanded`: Whether it is open; its own state when null.
- `bool initiallyExpanded = false`: Whether it is open at first, while it keeps its own state.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it opens or closes.
- `bool enabled = true`: Whether it can be used.
- `int? headingLevel`: The level of the heading its row is, from 1 to 6; none is said when null.
- `bool maintainState = false`: Whether what it opens keeps its state while it is closed.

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
