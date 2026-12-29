# Disclosure: `LedgerDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`LedgerAccordion`](accordion.md) for several of them in a row.
- [`LedgerPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`LedgerDisclosure(…)`

- `required Widget title`: The line's text.
- `required Widget child`: What it folds.
- `Widget? note`: The mono note at the line's end.
- `bool initiallyOpen = false`: Whether it is open at first.
- `bool? open`: Whether it is open, when the page holds it: a press tells `onChanged`, and the page opens or folds it by this (as when a pick inside it is done).
- `ValueChanged<bool>? onChanged`: Called as it opens (true) or folds.
- `Object? value`: Which section of a `LedgerAccordion` it is: the accordion keeps its open state by this value.
- `int? headingLevel`: The title's level as a heading (1 to 6), as the page's outline places it; a `LedgerAccordion`'s sections take the accordion's.

## Read pickup instructions

Open Pickup instructions to find the collection point. Close the section and the instructions disappear.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ReadPickup extends StatelessWidget {
  const ReadPickup({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const LedgerDisclosure(
        title: Text('Pickup instructions'),
        child: Text('Collect your parcel at the front desk.'),
      ),
    ),
  );
}
```
