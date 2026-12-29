# Side sheet: `showBrutalSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showBrutalSheet`](bottom-sheet.md) on a phone.
- [`BrutalSplitView`](resizable-panels.md) for two views that are always open.
- [`BrutalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBrutalSideSheet<T>(…)` gives `Future<T?>`: Opens a panel the full height of the screen from its end edge (start, with `fromStart`) under the look's scrim: a title row with a square close cell, a rule, then `builder`'s content, scrolling.

- `required BuildContext context`
- `required String title`: Heading at the top of the panel.
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `double width = 380`: Requested width of the open panel.
- `bool fromStart = false`: Opens from the reading start edge.

Used with it: [`BrutalButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => BrutalButton(
    child: Text('File details'),
    onPressed: () => showBrutalSideSheet<void>(
      context: context,
      title: 'File details',
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
