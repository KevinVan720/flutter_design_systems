# Disclosure: `CarbonDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`CarbonAccordion`](accordion.md) for several of them in a row.
- [`CarbonPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`CarbonDisclosure(…)`

- `required Widget title`: Its heading (a `Text` takes the label style).
- `required Widget child`: What it holds.
- `bool initiallyOpen = false`: Whether it starts open.
- `ValueChanged<bool>? onOpenChanged`: Called as it opens (true) or closes.
- `String? semanticLabel`: Its heading's name to a screen reader; null: `title`'s text.
- `Object? value`: What tells it from the others in a `CarbonAccordion`, which then keeps whether it is open.
- `int? headingLevel`: The level of the title as a heading for a screen reader, from 1 to 6.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const CarbonDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
