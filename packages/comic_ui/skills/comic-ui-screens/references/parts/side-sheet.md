# Side sheet: `ComicSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`ComicBottomSheet`](bottom-sheet.md) on a phone.
- [`ComicResizable`](resizable-panels.md) for two views that are always open.
- [`ComicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`ComicSheet(…)`

- `Widget? title`: Heading inside the sheet.
- `required Widget child`: Details shown below the heading.
- `List<Widget> actions = const []`: Buttons along the foot.
- `VoidCallback? onClose`: Handles the close button.
- `String? closeLabel`: What a screen reader calls the close.
- `bool showClose = true`: Whether the close shows when `onClose` is null.

Used with it: [`ComicButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:comic_ui/comic_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ComicButton(
    child: Text('File details'),
    onPressed: () => showComicSheet<void>(
      context,
      builder: (_) => const ComicSheet(
        title: Text('File details'),
        child: Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
  );
}
```
