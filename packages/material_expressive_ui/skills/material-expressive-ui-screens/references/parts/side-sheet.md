# Side sheet: `ExpressiveSheet.show`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showExpressiveBottomSheet`](bottom-sheet.md) on a phone.
- [`ExpressiveResizable`](resizable-panels.md) for two views that are always open.
- [`ExpressiveDialog`](dialog.md) for a question that has to be answered.

## How it is made

`ExpressiveSheet.show<T>(context, …)` gives `Future<T?>`: Opens a side sheet holding `builder`'s content, headed `title`, from `edge`; completes with the value it closes with.

- `BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `String? title`: Heading at the top of the panel.
- `List<Widget> actions = const <Widget>[]`
- `RawSheetEdge edge = RawSheetEdge.end`: Chooses the reading start or end.
- `double width = 360`: Requested panel width.
- `bool useRootNavigator = true`

Used with it: [`ExpressiveFilledButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('File details'),
    onPressed: () => ExpressiveSheet.show<void>(
      context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
