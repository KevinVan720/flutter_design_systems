# Disclosure: `SpectrumDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`SpectrumAccordion`](accordion.md) for several of them in a row.
- [`SpectrumPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`SpectrumDisclosure(…)`

- `required Widget title`: The heading, usually a `Text`.
- `required Widget child`: The content that shows when it is open.
- `Widget? trailing`: A count or a status after the heading.
- `Object? value`: Identifies the section inside a `SpectrumAccordion`.
- `bool? expanded`: Whether it is open, when your code keeps that. Null lets the disclosure keep it.
- `bool initiallyExpanded = false`: Whether it is open at first.
- `ValueChanged<bool>? onExpansionChanged`: Called with true when it opens and false when it closes.
- `bool enabled = true`: Whether the heading can be pressed.
- `SpectrumSize? size`: The size of the title; when null, that of its accordion, or medium without one.
- `SpectrumDisclosureDensity? density`: How much room the heading has.
- `bool? quiet`: Whether there are no lines above and below.
- `int? headingLevel`: The level of the heading for a screen reader, from 1 to 6.
- `bool maintainState = false`: Whether the content keeps its state while it is closed.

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
