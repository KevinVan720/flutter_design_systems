# Disclosure: `RetroDesktopDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`RetroDesktopAccordion`](accordion.md) for several of them in a row.
- [`RetroDesktopPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`RetroDesktopDisclosure(…)`

- `required Widget title`: The heading.
- `Widget? subtitle`: The text below the heading.
- `required Widget child`: What opens.
- `bool initiallyExpanded = false`: Whether it is open at first, if you don't give `expanded`.
- `bool? expanded`: Whether it is open, if you keep the state yourself; null lets it keep its own.
- `ValueChanged<bool>? onExpansionChanged`: Called when it opens or closes.
- `bool enabled = true`: Whether it can be used.
- `Object? value`: What identifies it in a `RetroDesktopAccordion`; null keeps its state out of the accordion's.
- `int? headingLevel`: The level of its heading for a screen reader, from 1 to 6; null takes the accordion's, or none.

Used with it: [`RetroDesktopSurface`](page.md).

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: const RetroDesktopDisclosure(
          title: Text('Pickup instructions'),
          child: Text('Collect your parcel at the front desk.'),
        ),
      ),
    ),
  );
}
```
