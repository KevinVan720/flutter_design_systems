# Dialog: `BrutalDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`BrutalPopover`](popover.md) for a note about one thing on the screen.
- [`showBrutalSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showBrutalToast`](toast.md) to say that something is done.

## How it is made

`BrutalDialog(…)`

- `required Widget title`: Heading that names the dialog.
- `Widget? icon`: Adds an icon to the component.
- `Widget? content`: Widget below the title.
- `List<Widget> actions = const []`: Footer cells, with the primary BrutalDialogAction last.

Used with it: [`BrutalButton`](button.md), [`BrutalDialogAction`](over-the-page.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:brutal_ui/brutal_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => BrutalButton.filled(
    child: Text('View draft details'),
    onPressed: () => showBrutalDialog<void>(
      context: context,
      builder: (dialogContext) => BrutalDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          BrutalDialogAction(
            label: Text('Done'),
            isDefaultAction: true,
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
```
