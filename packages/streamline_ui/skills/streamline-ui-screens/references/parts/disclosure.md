# Disclosure: `StreamlineDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`StreamlineAccordion`](accordion.md) for several of them in a row.
- [`StreamlinePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`StreamlineDisclosure(…)`

- `required Widget title`: The title, which is always shown.
- `required Widget child`: The content shown while it is open.
- `Widget? leading`: An icon before the title.
- `Widget? trailing`: A short note before the arrow, as a count or a total.
- `Object? value`: What stands for it in a `StreamlineAccordion`.
- `bool? expanded`: Whether it is open; null keeps this inside.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called when it opens or closes.
- `bool enabled = true`: Whether it can be opened and closed.
- `bool maintainState = false`: Whether `child` stays built while it is closed.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: StreamlineDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
