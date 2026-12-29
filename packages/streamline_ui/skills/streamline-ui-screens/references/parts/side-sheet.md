# Side sheet: `showStreamlineSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showStreamlineBottomSheet`](bottom-sheet.md) on a phone.
- [`StreamlineSplitView`](resizable-panels.md) for two views that are always open.
- [`showStreamlineDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showStreamlineSideSheet<T>(…)` gives `Future<T?>`: Shows a `StreamlineSideSheet` built by `builder`, slid in from `edge` over a darkened page.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the sheet's content.
- `Widget? title`: The sheet's heading, with a close key beside it.
- `List<Widget> footer = const []`: Keys at the foot of the sheet.
- `String? semanticLabel`
- `RawSheetEdge edge = RawSheetEdge.end`: The edge it slides from: the end of the reading direction by default.
- `double width = 380`: The sheet's width.
- `bool barrierDismissible = true`

Used with it: [`StreamlineButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton(
    onPressed: () => showStreamlineSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
