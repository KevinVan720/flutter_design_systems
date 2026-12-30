# Disclosure: `MinimalDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`MinimalAccordion`](accordion.md) for several of them in a row.
- [`MinimalPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`MinimalDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What it shows when it is open.
- `Widget? subtitle`: A second line under the title.
- `Widget? icon`: An icon before the title.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `bool? expanded`: Whether it is open; null keeps it inside.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new state when it is pressed.
- `EdgeInsetsGeometry padding`: The padding around `child`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Object? value`: What tells it from the others in a `MinimalAccordion`, which then keeps whether it is open.
- `int? headingLevel`: The level of the title as a heading for a screen reader, from 1 to 6.
- `bool enabled = true`: Whether it can be opened and closed.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const MinimalDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
