# Disclosure: `PixelDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`PixelAccordion`](accordion.md) for several of them in a row.
- [`PixelPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`PixelDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What it shows when it is open.
- `Widget? leading`: An icon before the title, after the arrow.
- `Widget? trailing`: Something at the end of the title, such as a count.
- `Object? value`: The value that stands for it in a `PixelAccordion`.
- `bool? expanded`: Whether it is open; when null, it keeps this itself.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called with true when it opens and false when it closes.
- `bool enabled = true`: Whether it can be opened and closed.
- `bool maintainState = false`: Whether `child` keeps its state while it is hidden.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: PixelDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
