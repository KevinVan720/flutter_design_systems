# Disclosure: `ClayDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`ClayAccordion`](accordion.md) for several of them in a row.
- [`ClayPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`ClayDisclosure(…)`

- `required Widget title`: Its title.
- `required Widget child`: What it holds.
- `Widget? subtitle`: A line under the title.
- `bool? expanded`: Whether it is open, when the caller keeps it; null: it keeps its own.
- `bool initiallyExpanded = false`: Whether it starts open, when it keeps its own.
- `ValueChanged<bool>? onExpansionChanged`: It opened (true) or closed.
- `Object? value`: What stands for it in a `ClayAccordion`.
- `int? headingLevel`: The level of the title as a heading, from 1 to 6, for a screen reader.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:clay_ui/clay_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ClayDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
