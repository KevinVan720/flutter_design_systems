# Disclosure: `SpectrumDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`SpectrumAccordion`](accordion.md) for several of them in a row.
- [`SpectrumPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`SpectrumDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: The content.
- `Widget? trailing`: A button at the end of the title, which has its own press.
- `Object? value`: The value it stands for in the `SpectrumAccordion.expanded` of its group.
- `bool? expanded`: Whether it is open; when null, it keeps this itself.
- `bool initiallyExpanded = false`: Whether it is open at first, when `expanded` is null.
- `ValueChanged<bool>? onExpansionChanged`: Called with the new value when the title is pressed.
- `bool enabled = true`: Whether it can be opened and closed.
- `SpectrumSize? size`: The size of the title; when null, that of its accordion, or medium without one.
- `SpectrumDisclosureDensity? density`: The height of the title; when null, that of its accordion.
- `bool? quiet`: Whether it has no lines above and below; when null, as in its accordion.
- `int? headingLevel`: The level of the title as a heading for a screen reader, from 1 to 6.
- `bool maintainState = false`: Whether `child` keeps its state while it is hidden.

## Its pieces

`SpectrumDisclosureDensity`: `compact`, `regular`, `spacious`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: const SingleChildScrollView(
      child: SpectrumDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
