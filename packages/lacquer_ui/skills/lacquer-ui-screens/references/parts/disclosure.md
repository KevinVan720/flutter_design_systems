# Disclosure: `LacquerDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`LacquerAccordion`](accordion.md) for several of them in a row.
- [`LacquerPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`LacquerDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What it shows when it is open.
- `Widget? subtitle`: A second line below the title.
- `bool? expanded`: Whether it is open, when the caller keeps it; null: it keeps its own.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called with true when it opens, and with false when it closes.
- `Object? value`: The value that a `LacquerAccordion` knows it by; without one, it keeps for itself whether it is open.
- `int? headingLevel`: The level of the title as a heading for a screen reader, from 1 to 6; null uses that of the `LacquerAccordion`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const LacquerDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
