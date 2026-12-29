# Side sheet: `showCyberdeckSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showCyberdeckBottomSheet`](bottom-sheet.md) on a phone.
- [`CyberdeckSplitView`](resizable-panels.md) for two views that are always open.
- [`CyberdeckDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCyberdeckSideSheet<T>(…)` gives `Future<T?>`: Shows a modal `CyberdeckSideSheet` on ui_core's `RawSideSheetRoute`, running down to the shell's navigation bar only and covering any page footer below it.

- `required BuildContext context`: The context the sheet opens over.
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel, in capitals.
- `String? semanticLabel`
- `List<Widget> footer = const []`: Keys along the panel’s foot, the main one last.
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 360`: Requested width of the open panel.
- `bool barrierDismissible = true`: Whether a tap on the scrim closes the panel.

Used with it: [`CyberdeckButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckButton(
    onPressed: () => showCyberdeckSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
