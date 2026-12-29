# Disclosure: `ApplianceDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`ApplianceAccordion`](accordion.md) for several of them in a row.
- [`AppliancePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`ApplianceDisclosure(…)`

- `required Widget title`: The row's text.
- `required Widget child`: What the lid covers.
- `Widget? subtitle`: A second line under the title.
- `bool? open`: Whether it is open, when you hold it.
- `ValueChanged<bool>? onChanged`: Called with its new state.
- `bool initiallyOpen = false`: Whether it starts open, when it holds its own.
- `Object? value`: The section's name in an `ApplianceAccordion`'s open set; null alone.
- `int? headingLevel`: The row's level as a heading to a screen reader, 1 to 6, where the page's outline places it.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ApplianceDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
