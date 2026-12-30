# Disclosure: `CivicDetails`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`CivicAccordion`](accordion.md) for several of them in a row.
- [`CivicPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`CivicDetails(…)`

- `required Widget title`: The line, such as "Help with proof of address".
- `required Widget child`: The content, shown while it is open.
- `bool initiallyExpanded = false`: Whether it is open at first.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it is open, when that changes.
- `FocusNode? focusNode`: The focus node; null creates one.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const CivicDetails(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
