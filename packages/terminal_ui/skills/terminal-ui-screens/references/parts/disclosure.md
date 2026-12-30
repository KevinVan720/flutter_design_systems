# Disclosure: `TermDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`TermAccordion`](accordion.md) for several of them in a row.
- [`TermPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`TermDisclosure(…)`

- `required Widget title`: Its title.
- `required Widget child`: What is shown while it is open.
- `bool initiallyExpanded = false`: Whether it begins open.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it is open when that changes.
- `Object? value`: What a `TermAccordion` knows this section by; null keeps it out of the accordion's open sections.
- `int? headingLevel`: The level of the title as a heading for a screen reader, from 1 to 6; null takes that of the `TermAccordion`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const TermDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
