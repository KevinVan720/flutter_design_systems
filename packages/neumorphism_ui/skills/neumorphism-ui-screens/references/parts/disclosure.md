# Disclosure: `NeumorphicDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`NeumorphicAccordion`](accordion.md) for several of them in a row.
- [`NeumorphicPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`NeumorphicDisclosure(…)`

- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `required Widget title`: The primary heading.
- `Widget? subtitle`: Supporting text displayed with the primary content.
- `required Widget child`: The content placed inside this component.
- `bool initiallyExpanded = false`: The initial open state when expanded is not controlled.
- `bool? expanded`: The controlled open state, or null to keep local state.
- `ValueChanged<bool>? onExpansionChanged`: Reports when the user requests a different open state.
- `bool enabled = true`: Whether the control accepts user interaction.
- `bool isFirst = false`: Whether this is the first row, without a preceding separator.
- `FocusNode? focusNode`: An optional externally owned focus node.
- `Object? value`: Which section of a `NeumorphicAccordion` it is: the accordion keeps its open state by this value.
- `int? headingLevel`: The heading's level (1 to 6), as the page's outline places it; a `NeumorphicAccordion`'s sections take the accordion's.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const NeumorphicDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
