# Dialog: `CyberdeckDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`CyberdeckPopover`](popover.md) for a note about one thing on the screen.
- [`showCyberdeckBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showCyberdeckToast`](toast.md) to say that something is done.

## How it is made

`CyberdeckDialog(…)`

- `required Widget title`: What the dialog asks or says.
- `String? semanticLabel`: The name for a screen reader; null reads the `title`.
- `Widget? icon`: The icon before the title; null shows a diamond.
- `Widget? content`: More: a sentence, a field.
- `List<Widget> actions = const []`: Its buttons, the main one last.
- `bool isDestructiveAction = false`: Whether it confirms a loss: the hazard band and the line in the error colour.
- `bool capitals = true`: Whether the title is in capitals.

Used with it: [`CyberdeckButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => CyberdeckButton.primary(
    onPressed: () => showCyberdeckDialog<void>(
      context: context,
      builder: (dialogContext) => CyberdeckDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CyberdeckButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
```
