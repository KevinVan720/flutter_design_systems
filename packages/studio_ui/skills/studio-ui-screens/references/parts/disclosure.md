# Disclosure: `StudioDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`StudioAccordion`](accordion.md) for several of them in a row.
- [`StudioPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`StudioDisclosure(…)`

- `required Widget title`: The title, which is always shown.
- `required Widget child`: The content shown while it is open.
- `bool initiallyExpanded = false`: Whether it is open at first.
- `ValueChanged<bool>? onExpansionChanged`: Called when it opens or closes.
- `Object? value`: What stands for it in a `StudioAccordion`.
- `int? headingLevel`: The level of the title as a heading, from 1 to 6, for a screen reader.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:studio_ui/studio_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const StudioDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
