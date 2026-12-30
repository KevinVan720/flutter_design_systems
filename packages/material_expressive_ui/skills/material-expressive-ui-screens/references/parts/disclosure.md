# Disclosure: `ExpressiveDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`ExpressiveAccordion`](accordion.md) for several of them in a row.
- [`ExpressivePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`ExpressiveDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What it shows when it is open.
- `Widget? overline`: A small text above the title.
- `Widget? subtitle`: A text below the title.
- `Widget? leading`: Something before the title, such as an icon.
- `bool? expanded`: Whether it is open, when you keep that yourself.
- `bool initiallyExpanded = false`: Whether it is open at first, when it keeps that itself.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new value when the user opens or closes it.
- `bool enabled = true`: Whether it can be opened and closed.
- `EdgeInsetsGeometry? contentPadding`: The space around `child`; that of a row when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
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
