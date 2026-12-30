# Disclosure: `PolariscopeDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`PolariscopeAccordion`](accordion.md) for several of them in a row.
- [`PolariscopePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`PolariscopeDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What it shows when it is open.
- `Widget? leading`: What is before the title, such as an icon.
- `Widget? trailing`: Something at the end of the title, such as a count or a status.
- `Object? value`: Its value in a `PolariscopeAccordion`, different for each row.
- `bool? expanded`: Whether it is open; when null, it keeps this itself.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called when it opens or closes.
- `bool enabled = true`: Whether it can be opened and closed.
- `bool maintainState = false`: Whether `child` keeps its state while it is hidden.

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
