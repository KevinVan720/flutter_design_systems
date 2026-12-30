# Disclosure: `RetroDesktopDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`RetroDesktopAccordion`](accordion.md) for several of them in a row.
- [`RetroDesktopPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`RetroDesktopDisclosure(…)`

- `required Widget title`: The heading displayed above the content.
- `Widget? subtitle`: Supporting text shown with the main content.
- `required Widget child`: The widget displayed inside this part.
- `bool initiallyExpanded = false`: Whether the disclosure starts expanded when uncontrolled.
- `bool? expanded`: The controlled disclosure state, or null to manage it internally.
- `ValueChanged<bool>? onExpansionChanged`: Reports a request to expand or collapse the disclosure.
- `bool enabled = true`: Whether the part accepts user interaction.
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
