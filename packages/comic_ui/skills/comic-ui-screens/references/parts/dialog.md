# Dialog: `ComicDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`ComicPopover`](popover.md) for a note about one thing on the screen.
- [`ComicBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showComicSnackBar`](toast.md) to say that something is done.

## How it is made

`ComicDialog(…)`

- `required Widget title`: Heading that names the dialog.
- `Widget? message`: Short body text.
- `List<Widget> content = const []`: Adds widgets below the message.
- `List<Widget> actions = const []`: Buttons at the foot of the panel.
- `ComicTone? tone`: Selects the panel’s tone.
- `Widget? icon`: Adds an icon to the component.
- `bool lettered = true`: Whether the title is set in capitals in the Bangers display face.

## Its pieces

`ComicTone`: `info`, `success`, `warning`, `danger`

Used with it: [`ComicButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:comic_ui/comic_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ComicButton.filled(
    child: Text('View draft details'),
    onPressed: () => showComicDialog<void>(
      context,
      builder: (dialogContext) => ComicDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          ComicButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
```
