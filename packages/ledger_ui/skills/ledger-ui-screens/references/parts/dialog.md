# Dialog: `LedgerDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`LedgerPopover`](popover.md) for a note about one thing on the screen.
- [`LedgerSheet.show`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`LedgerToast.show`](toast.md) to say that something is done.

## How it is made

`LedgerDialog(…)`

- `required Widget title`: Heading on the paper slip.
- `Widget? body`: Text beneath the heading.
- `List<Widget> children = const []`: Adds widgets after the body text.
- `LedgerDialogType type = LedgerDialogType.confirm`: Acknowledgement, confirmation or destructive decision.
- `Widget? confirmLabel`: The label on the confirming action.
- `Widget? cancelLabel`: Sets the text on the dismissing action.
- `VoidCallback? onConfirmPressed`: Handles the confirming action on an inline dialog.
- `VoidCallback? onCancelPressed`: Handles the dismissing action on an inline dialog.
- `List<LedgerDialogAction>? actions`: Buttons in place of the two of `type`, the main one last.

`LedgerDialog.show(context, …)` gives `Future<bool?>`: Shows a dialog over the page.

- `BuildContext context`
- `required String title`: Heading on the paper slip.
- `String? body`: Text beneath the heading.
- `List<Widget> children = const []`: Adds widgets after the body text.
- `LedgerDialogType type = LedgerDialogType.confirm`: Acknowledgement, confirmation or destructive decision.
- `String? confirmLabel`: The label on the confirming action.
- `String? cancelLabel`: Sets the text on the dismissing action.

`LedgerDialog.showActions<T>(context, …)` gives `Future<T?>`: Shows a dialog with `actions` over the page.

- `BuildContext context`
- `required String title`: Heading on the paper slip.
- `required List<LedgerDialogAction> actions`
- `String? body`: Text beneath the heading.
- `List<Widget> children = const []`: Adds widgets after the body text.

## Its pieces

`LedgerDialogAction(label, …)`

- `String label`: Its label.
- `VoidCallback? onPressed`: Called when pressed.
- `Object? value`: The result of `LedgerDialog.showActions` when this button is pressed.
- `bool isDefaultAction = false`: Whether it is the main button: it is green.
- `bool isDestructiveAction = false`: Whether it deletes something: it is red.

`LedgerDialogType`: `confirm`, `destructive`, `acknowledge`

Used with it: [`LedgerButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => LedgerButton.filled(
    Text('View draft details'),
    onPressed: () => LedgerDialog.show(
      context,
      title: 'Draft details',
      body: 'Only visible to you until you publish',
      type: LedgerDialogType.acknowledge,
      confirmLabel: 'Done',
    ),
  );
}
```
