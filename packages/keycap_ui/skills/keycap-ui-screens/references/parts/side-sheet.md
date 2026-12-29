# Side sheet: `showKeycapSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showKeycapBottomSheet`](bottom-sheet.md) on a phone.
- [`KeycapSplitView`](resizable-panels.md) for two views that are always open.
- [`KeycapDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showKeycapSideSheet<T>(…)` gives `Future<T?>`: Slides a `KeycapSideSheet` in from `edge` (the end, by default), the keyboard dimmed under it; a swipe toward its edge, Escape or a tap on the dimmed keyboard closes it.

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel.
- `String? semanticLabel`
- `List<Widget> footer = const []`
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 380`: Requested width of the open panel.

Used with it: [`KeycapButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => KeycapButton(
    onPressed: () => showKeycapSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
