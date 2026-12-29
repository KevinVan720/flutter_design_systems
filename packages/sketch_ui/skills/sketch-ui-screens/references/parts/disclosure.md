# Disclosure: `SketchDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`SketchAccordion`](accordion.md) for several of them in a row.
- [`SketchPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`SketchDisclosure(…)`

- `required Widget title`: Its heading.
- `required Widget child`: What it holds.
- `bool initiallyOpen = false`: Whether it starts open.
- `ValueChanged<bool>? onOpenChanged`: Called as it opens (true) or closes.
- `String? semanticLabel`: Its heading's name to a screen reader; null: `title`'s text.
- `Object? value`: Which section of a `SketchAccordion` it is: the accordion keeps its open state by this value.
- `int? headingLevel`: The heading's level (1 to 6), as the page's outline places it; a `SketchAccordion`'s sections take the accordion's.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const SketchDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
