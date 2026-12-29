# Bottom sheet: `ComicBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`ComicSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showComicActionSheet`](action-sheet.md) for a few commands on one item.
- [`ComicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`ComicBottomSheet(…)`

- `Widget? title`: Heading inside the sheet.
- `Widget? child`: Details shown below the heading.
- `List<Widget>? slivers`: A scrollable sliver body and its optional controller.
- `ScrollController? controller`: The caller-owned editing controller.
- `List<Widget> actions = const []`: Actions below its content.
- `VoidCallback? onClose`: Handles the close button.
- `String? closeLabel`: Overrides the localized close label.
- `bool showClose = true`: Whether to offer a close button when the route supplies its callback.

Used with it: [`ComicButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:comic_ui/comic_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ComicButton(
    child: Text('Delivery note'),
    onPressed: () => showComicBottomSheet<void>(
      context,
      builder: (_) => const ComicBottomSheet(
        title: Text('Delivery note'),
        child: Text('Leave the parcel at the side door.'),
      ),
    ),
  );
}
```
