# Bottom sheet: `LedgerSheet.show`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`LedgerSideSheet.show`](side-sheet.md) for details beside the page on a wide window.
- [`LedgerActionSheet.show`](action-sheet.md) for a few commands on one item.
- [`LedgerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`LedgerSheet.show<T>(context, …)` gives `Future<T?>`: Raises a transient sheet over the whole app (the app's root navigator, `LedgerHost.navigatorOf`): an `LedgerSheetShell` headed by `title`, holding `builder`'s parts and `foot`'s actions.

- `BuildContext context`
- `required String title`: Heading at the top of the panel.
- `required List<Widget> Function(BuildContext) builder`: Builds the content inside the sheet.
- `List<Widget> Function(BuildContext)? foot`: Builds actions below the scrolling body.
- `bool close = true`: Shows the close button in the heading.
- `bool confirm = false`

Used with it: [`LedgerButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => LedgerButton(
    Text('Delivery note'),
    onPressed: () => LedgerSheet.show<void>(
      context,
      title: 'Delivery note',
      builder: (_) => [const Text('Leave the parcel at the side door.')],
    ),
  );
}
```
