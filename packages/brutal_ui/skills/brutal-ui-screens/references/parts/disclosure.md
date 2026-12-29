# Disclosure: `BrutalDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`BrutalAccordion`](accordion.md) for several of them in a row.
- [`BrutalPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`BrutalDisclosure(…)`

- `required Widget title`: The heading.
- `required Widget child`: What it shows when open.
- `Widget? subtitle`: A line under the heading, in the muted colour.
- `bool? expanded`: Controls whether the detail is expanded. Leave it unset for internal state.
- `bool initiallyExpanded = false`: Where its own state starts.
- `ValueChanged<bool>? onExpansionChanged`: Called with the state a press asks for.
- `Object? value`: Its name in a `BrutalAccordion`'s open set; null keeps its own state.
- `int? headingLevel`: The heading's level to a screen reader, 1 to 6, where the page's outline places it.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const BrutalDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
