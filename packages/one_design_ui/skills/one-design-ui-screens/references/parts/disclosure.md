# Disclosure: `OneDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`OneAccordion`](accordion.md) for several of them in a row.
- [`OnePopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`OneDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What it opens.
- `Widget? leading`: What is before the title.
- `Widget? trailing`: What is after the title, before the arrow.
- `Object? value`: What identifies it in an accordion.
- `bool? expanded`: Whether it is open, if you keep the state yourself; null lets it keep its own.
- `bool initiallyExpanded = false`: Whether it is open at first, if you don't give `expanded`.
- `ValueChanged<bool>? onExpansionChanged`: Called with whether it is open now.
- `bool enabled = true`: Whether it can be used.
- `int? headingLevel`: The level of its heading for a screen reader, from 1 to 6; null for none.
- `bool maintainState = false`: Whether what it opens keeps its state while it is closed.

`OneDisclosure.section(…)`: The title of a group on a page, which shows and hides the cards in `child`. Without `leading`.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:one_design_ui/one_design_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: OneDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
