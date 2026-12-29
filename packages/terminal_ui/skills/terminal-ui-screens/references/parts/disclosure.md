# Disclosure: `TermDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`TermAccordion`](accordion.md) for several of them in a row.
- [`TermPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`TermDisclosure(…)`

- `required Widget title`: The main heading or row label.
- `required Widget child`: Supplies the contents of the component.
- `bool initiallyExpanded = false`: Sets the initial open state for an uncontrolled disclosure.
- `ValueChanged<bool>? onExpansionChanged`: Receives the updated open state.
- `Object? value`: Which section of a `TermAccordion` it is: the accordion keeps its open state by this value.
- `int? headingLevel`: The title's level as a heading (1 to 6), as the page's outline places it; a `TermAccordion`'s sections take the accordion's.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const TermDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
