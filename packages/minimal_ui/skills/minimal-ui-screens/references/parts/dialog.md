# Dialog: `MinimalDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`MinimalPopover`](popover.md) for a note about one thing on the screen.
- [`showMinimalBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showMinimalSnackBar`](toast.md) to say that something is done.

## How it is made

`MinimalDialog(…)`

- `required Widget title`: Heading that names this route.
- `Widget? message`: Text explaining the decision.
- `Widget? confirmLabel`: Label on the confirming action.
- `Widget? cancelLabel`: Adds a second action that returns false.
- `bool destructive = false`: Applies the destructive treatment to the confirming action.
- `VoidCallback? onConfirm`: Runs when the reader confirms.
- `VoidCallback? onCancel`: Runs when the reader cancels.
- `List<RawDialogAction>? actions`: The answers, in place of the confirm and the cancel, for a question with more than two (Cancel, Discard, Save changes): the dismissive one first, the main one last.
- `bool? autofocus`: Requests focus for an inline dialog. The raised dialog focuses the safe action.
- `bool? elevated`: Controls the shadow below the dialog.

Used with it: [`MinimalButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('View draft details'),
    onPressed: () => showMinimalDialog<bool>(
      context,
      builder: (_) => const MinimalDialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        confirmLabel: Text('Done'),
      ),
    ),
  );
}
```
