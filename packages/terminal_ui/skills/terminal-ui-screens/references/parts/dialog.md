# Dialog: `TermDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`TermPopover`](popover.md) for a note about one thing on the screen.
- [`TermSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showTermToast`](toast.md) to say that something is done.

## How it is made

`TermDialog(…)`

- `required Widget title`: Heading that identifies the dialog.
- `Widget? content`: Widget inside the box-drawn pane.
- `List<Widget> actions = const []`: Action buttons in reading order.
- `Widget? footer`: Key hints in the bottom line.
- `int cols = 56`: Maximum width in character cells.

Used with it: [`TermButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => TermButton.filled(
    label: Text('View draft details'),
    onPressed: () => showTermDialog(
      context: context,
      builder: (context) => TermDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          TermButton.filled(
            label: Text('Done'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}
```
