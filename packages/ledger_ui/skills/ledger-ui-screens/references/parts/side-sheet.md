# Side sheet: `LedgerSideSheet.show`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`LedgerSheet.show`](bottom-sheet.md) on a phone.
- [`LedgerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`LedgerSideSheet.show<T>(context, …)` gives `Future<T?>`: Opens a sheet over the whole app.

- `BuildContext context`
- `required String title`: Heading at the top of the panel.
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `List<Widget> Function(BuildContext)? foot`
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 400`: Requested width of the open panel.

Used with it: [`LedgerButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => LedgerButton(
    Text('File details'),
    onPressed: () => LedgerSideSheet.show<void>(
      context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
