# Disclosure: `GlossDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`GlossAccordion`](accordion.md) for several of them in a row.
- [`GlossPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`GlossDisclosure(…)`

- `required Widget title`: What it is about.
- `required Widget child`: What it opens to.
- `Widget? subtitle`: A line under the title.
- `bool? expanded`: Controls whether the detail is expanded. Leave it unset for internal state.
- `bool initiallyExpanded = false`: Whether it starts open, when it holds its own.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it is now open.
- `Object? value`: Its name in a `GlossAccordion`'s open set; null keeps its own state.
- `int? headingLevel`: The title's level as a heading to a screen reader, 1 to 6, where the page's outline places it.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:gloss_ui/gloss_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const GlossDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
