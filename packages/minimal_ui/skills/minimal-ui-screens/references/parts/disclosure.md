# Disclosure: `MinimalDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`MinimalAccordion`](accordion.md) for several of them in a row.
- [`MinimalPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`MinimalDisclosure(…)`

- `required Widget title`: What it holds.
- `required Widget child`: What opens under the row.
- `Widget? subtitle`: A line under the title.
- `Widget? icon`: An icon before the title.
- `bool initiallyExpanded = false`: Open on first build, when the page does not hold the state.
- `bool? expanded`: The open state, when the page holds it.
- `ValueChanged<bool>? onExpansionChanged`: Receives the new expanded state.
- `EdgeInsetsGeometry padding`: The air around child under the row.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.
- `Object? value`: Which section of a `MinimalAccordion` it is: the accordion keeps its open state by this value.
- `int? headingLevel`: The title's level as a heading (1 to 6), as the page's outline places it; a `MinimalAccordion`'s sections take the accordion's.
- `bool enabled = true`: Whether a person may open and shut it; turned off, the row dims and takes no press.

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
