# Disclosure: `StudioDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`StudioAccordion`](accordion.md) for several of them in a row.
- [`StudioPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`StudioDisclosure(…)`

- `required Widget title`: What it is about.
- `required Widget child`: What it shows open.
- `bool initiallyExpanded = false`: Whether it starts open.
- `ValueChanged<bool>? onExpansionChanged`: Called as it opens or closes.
- `Object? value`: Which section of a `StudioAccordion` it is: the accordion keeps its open state by this value.
- `int? headingLevel`: The title's level as a heading (1 to 6), as the page's outline places it; a `StudioAccordion`'s sections take the accordion's.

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
