# Disclosure: `PolariscopeDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`PolariscopeAccordion`](accordion.md) for several of them in a row.
- [`PolariscopePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`PolariscopeDisclosure(…)`

- `required Widget title`: The heading, usually a `Text`.
- `required Widget child`: What it shows when open.
- `Widget? leading`: Before the heading: an icon.
- `Widget? trailing`: After the heading: a count, a status.
- `Object? value`: Its value inside a `PolariscopeAccordion`.
- `bool? expanded`: Whether it is open, for a caller that keeps it; null: it keeps its own.
- `bool initiallyExpanded = false`: Whether it starts open, when it keeps its own.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it is open after a press.
- `bool enabled = true`: Whether the header takes presses.
- `bool maintainState = false`: Whether the body stays built while closed.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: PolariscopeDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
