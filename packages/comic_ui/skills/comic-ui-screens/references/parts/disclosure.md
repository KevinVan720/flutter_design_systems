# Disclosure: `ComicDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`ComicAccordion`](accordion.md) for several of them in a row.
- [`ComicPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`ComicDisclosure(…)`

- `required Widget title`: The header and accessible name.
- `required Widget child`: Content shown while expanded.
- `bool initiallyExpanded = false`: Initial state when uncontrolled.
- `bool? expanded`: A controlled state, or null to maintain state internally.
- `ValueChanged<bool>? onExpansionChanged`: Reports a requested state change once.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.
- `Object? value`: Its name in a `ComicAccordion`'s open set; null keeps its own state.
- `int? headingLevel`: The title's level as a heading to a screen reader, 1 to 6, where the page's outline places it.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const ComicDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
