# Disclosure: `PixelDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`PixelAccordion`](accordion.md) for several of them in a row.
- [`PixelPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`PixelDisclosure(…)`

- `required Widget title`: Its title.
- `required Widget child`: What unrolls under it.
- `Widget? leading`: A glyph before the title.
- `Widget? trailing`: A value or a key at the end of its row.
- `Object? value`: What names it to a `PixelAccordion` round it.
- `bool? expanded`: Whether it is open, when the caller keeps that; null: it keeps its own.
- `bool initiallyExpanded = false`: Whether it starts open, when it keeps its own state.
- `ValueChanged<bool>? onExpansionChanged`: Called with its new state.
- `bool enabled = true`: Whether it can be toggled.
- `bool maintainState = false`: Whether the body keeps its state while closed.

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
