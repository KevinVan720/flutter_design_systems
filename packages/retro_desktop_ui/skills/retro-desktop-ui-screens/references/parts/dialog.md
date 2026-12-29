# Dialog: `RetroDesktopDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`RetroDesktopPopover`](popover.md) for a note about one thing on the screen.
- [`RetroDesktopBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showRetroDesktopSnackBar`](toast.md) to say that something is done.

## How it is made

`RetroDesktopDialog(…)`

- `required Widget title`: Heading that identifies the dialog.
- `Widget? message`: Explanatory text below the heading.
- `List<Widget> content = const []`: Additional widgets below the message.
- `List<Widget> actions = const []`: Controls at the foot of the window.
- `RetroDesktopTone? tone`: Selects the alert illustration.
- `BoxConstraints constraints = const BoxConstraints(maxWidth: 520)`: Constrains the window's size, as `Dialog.constraints` does Material's: by default it is at most 520 wide, an alert's width.

## Its pieces

`RetroDesktopTone`: `info`, `success`, `warning`, `danger`

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopDialogAction`](over-the-page.md), [`RetroDesktopSurface`](page.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('View draft details'),
      onPressed: () => showRetroDesktopDialog(
        context,
        builder: (_) => const RetroDesktopDialog(
          title: Text('Draft details'),
          message: Text('Only visible to you until you publish'),
          actions: [
            RetroDesktopDialogAction(Text('Done'), isDefaultAction: true),
          ],
        ),
      ),
    ),
  );
}
```
