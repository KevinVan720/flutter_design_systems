# Disclosure: `KeycapDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`KeycapAccordion`](accordion.md) for several of them in a row.
- [`KeycapPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`KeycapDisclosure(…)`

- `required Widget title`: Its title.
- `required Widget child`: What opens.
- `Widget? subtitle`: Text under the title.
- `String? semanticLabel`: What a screen reader calls it: `title`'s text when it is a `Text`.
- `bool? expanded`: Whether it is open; its own state when null.
- `ValueChanged<bool>? onExpansionChanged`: Called with its new state.
- `bool initiallyExpanded = false`: Whether it starts open (when `expanded` is null).
- `Object? value`: Which section of a `KeycapAccordion` it is: the accordion keeps its open state by this value.
- `int? headingLevel`: The title's level as a heading (1 to 6), as the page's outline places it; a `KeycapAccordion`'s sections take the accordion's.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const KeycapDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
