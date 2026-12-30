# Disclosure: `HologramDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`HologramAccordion`](accordion.md) for several of them in a row.
- [`HologramPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`HologramDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: The content.
- `Widget? leading`: An icon before the title.
- `Widget? trailing`: What is at the end of the heading, such as a number.
- `Object? value`: Its value in a `HologramAccordion`.
- `bool? expanded`: Whether it is open, when the app remembers it; null leaves it to the component.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it opens.
- `bool enabled = true`: Whether it can be opened and closed.
- `bool maintainState = false`: Whether the content keeps its state while it is closed.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: HologramDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
