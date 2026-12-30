# Side sheet: `showWeSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showWeBottomSheet`](bottom-sheet.md) on a phone.
- [`WeSplitView`](resizable-panels.md) for two views that are always open.
- [`showWeDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showWeSideSheet<T>(…)` gives `Future<T?>`: Opens a sheet at the side of the window and returns what it is closed with; null when the user closes it another way.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the sheet's content.
- `Widget? title`: The sheet's heading, with a close button beside it.
- `List<Widget> actions = const []`: Buttons at the foot of the sheet.
- `String? semanticLabel`: Names the sheet for a screen reader when it has no title.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge it slides from: the end of the reading direction by default.
- `double width = 320`: The sheet's width.
- `bool barrierDismissible = true`: Whether a tap outside closes it.
- `bool showCloseButton = true`: Whether the close button stands beside the title.
- `bool flush = false`: Whether the content reaches to its edges, as a list does.

Used with it: [`WeButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => WeButton(
    onPressed: () => showWeSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
