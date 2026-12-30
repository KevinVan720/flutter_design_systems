# Disclosure: `LedgerDisclosure`

A disclosure hides a detail under a line that opens it.

**Use it** for something only some people need, such as pickup instructions.

**Use instead:**

- [`LedgerAccordion`](accordion.md) for several of them in a row.
- [`LedgerPopover`](popover.md) for a note that leaves the page as it is.

## How it is made

`LedgerDisclosure(…)`

- `required Widget title`: The title.
- `required Widget child`: What is inside.
- `Widget? note`: A short text at the end of the title's row.
- `bool initiallyOpen = false`: Whether it is open at first, without `open`.
- `bool? open`: Whether it is open; change it in `onChanged`.
- `ValueChanged<bool>? onChanged`: Called with whether it is open when it opens or closes.
- `Object? value`: What stands for it in the `LedgerAccordion` around it, which then keeps whether it is open.
- `int? headingLevel`: The level of the title as a heading for a screen reader, from 1 to 6.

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
