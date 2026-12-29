# Dialog: `StudioDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`StudioPopover`](popover.md) for a note about one thing on the screen.
- [`showStudioBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showStudioToast`](toast.md) to say that something is done.

## How it is made

`StudioDialog(…)`

- `required Widget title`: Heading on the panel.
- `Widget? content`: Widget below the heading.
- `List<Widget> actions = const []`: Action keys at the foot of the panel.

Used with it: [`StudioButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:studio_ui/studio_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => StudioButton.lit(
    Text('View draft details'),
    onPressed: () => showStudioDialog<void>(
      context: context,
      builder: (dialogContext) => StudioDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          StudioButton.lit(
            Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
```
