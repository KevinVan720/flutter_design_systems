# Dialog: `CivicDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`CivicPopover`](popover.md) for a note about one thing on the screen.
- [`showCivicBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`CivicToast.show`](toast.md) to say that something is done.

## How it is made

`CivicDialog(…)`

- `required Widget title`: Heading that names the dialog.
- `Widget? content`: Widget beneath the heading.
- `List<Widget> actions = const []`: Buttons below the message.

Used with it: [`CivicButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:civic_ui/civic_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});
  @override
  Widget build(BuildContext context) => CivicButton(
    child: const Text('View draft details'),
    onPressed: () => showCivicDialog<void>(
      context: context,
      builder: (dialogContext) => CivicDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CivicButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
  );
}
```
