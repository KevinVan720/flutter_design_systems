# Dialog: `ApplianceDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`AppliancePopover`](popover.md) for a note about one thing on the screen.
- [`showApplianceBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showApplianceToast`](toast.md) to say that something is done.

## How it is made

`ApplianceDialog(…)`

- `Widget? icon`: A glyph over `title` at its start, 24 across in the style's `iconColor` (the print unless given).
- `Widget? title`: Heading on the raised panel.
- `Widget? content`: Widget below the heading.
- `List<Widget> actions = const []`: Keys at the bottom, with the main action last.

Used with it: [`ApplianceButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ApplianceButton.filled(
    child: Text('View draft details'),
    onPressed: () => showApplianceDialog<void>(
      context: context,
      builder: (dialogContext) => ApplianceDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          ApplianceButton.filled(
            child: Text('Done'),
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    ),
  );
}
```
