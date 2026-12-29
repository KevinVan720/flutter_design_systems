# Disclosure: `CyberdeckDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`CyberdeckAccordion`](accordion.md) for several of them in a row.
- [`CyberdeckPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`CyberdeckDisclosure(…)`

- `required Widget title`: Header label.
- `required Widget child`: Body revealed while expanded.
- `bool initiallyExpanded = false`: Whether the disclosure starts open.
- `bool? expanded`: Whether it is open, when the caller keeps it; null: it keeps its own.
- `ValueChanged<bool>? onExpansionChanged`: It opened (true) or closed.
- `Object? value`: Its name in a `CyberdeckAccordion`'s open set; null keeps its own state.
- `int? headingLevel`: The header's level as a heading to a screen reader, 1 to 6, where the page's outline places it.
- `String? semanticLabel`: What a screen reader says for the header: `title`'s words when null.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const CyberdeckDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
