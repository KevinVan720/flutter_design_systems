# Disclosure: `FrostedDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`FrostedAccordion`](accordion.md) for several of them in a row.
- [`FrostedPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`FrostedDisclosure(…)`

- `required Widget title`: The main heading or row label.
- `required Widget child`: Supplies the contents of the component.
- `Widget? meta`: The text below the title.
- `Widget? leading`: What is before the title, such as an icon.
- `bool initiallyExpanded = false`: Sets the initial open state for an uncontrolled disclosure.
- `bool? expanded`: Sets the open state when the caller controls the disclosure.
- `ValueChanged<bool>? onExpansionChanged`: Receives the updated open state.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `Object? value`: What it is recognised by in a `FrostedAccordion`; null keeps its own state.
- `int? headingLevel`: The level of the heading for a screen reader, from 1 to 6.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const FrostedDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
