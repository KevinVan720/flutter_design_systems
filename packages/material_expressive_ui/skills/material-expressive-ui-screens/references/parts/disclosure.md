# Disclosure: `ExpressiveDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`ExpressiveAccordion`](accordion.md) for several of them in a row.
- [`ExpressivePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`ExpressiveDisclosure(…)`

- `required Widget title`: The header's main line.
- `required Widget child`: What opens beneath the header.
- `Widget? overline`: The header's overline.
- `Widget? subtitle`: The header's supporting text.
- `Widget? leading`: The header's leading content.
- `bool? expanded`: Controls whether the detail is expanded. Leave it unset for internal state.
- `bool initiallyExpanded = false`: Whether it starts open, uncontrolled.
- `ValueChanged<bool>? onExpansionChanged`: Told the next open state on a tap.
- `bool enabled = true`: Whether the header takes input.
- `EdgeInsetsGeometry? contentPadding`: Overrides the space around the row’s contents.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Whether the header takes focus when first built.
- `Object? value`: What identifies it in an `ExpressiveAccordion`, which then keeps whether it is open.
- `int? headingLevel`: The level of the title as a heading for a screen reader, from 1 to 6.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ExpressiveDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
