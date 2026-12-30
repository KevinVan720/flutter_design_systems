# Side sheet: `showRetroDesktopSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`RetroDesktopBottomSheet`](bottom-sheet.md) on a phone.
- [`RetroDesktopResizable`](resizable-panels.md) for two views that are always open.
- [`RetroDesktopDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showRetroDesktopSheet<T>(context, …)` gives `Future<T?>`: Opens a `RetroDesktopSheet` at the `edge` of the screen, and returns what it was closed with.

- `BuildContext context`
- `required String title`: Heading in the panel’s title bar.
- `required WidgetBuilder builder`: Builds the file details.
- `RawSheetEdge edge = RawSheetEdge.end`: Reading edge from which the panel opens.
- `double width = 360`: Preferred panel width.
- `Widget? icon`

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('File details'),
      onPressed: () => showRetroDesktopSheet<void>(
        context,
        title: 'File details',
        builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}
```
