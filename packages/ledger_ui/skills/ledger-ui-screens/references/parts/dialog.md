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
- `List<LedgerDialogAction>? actions`: Its actions, in reading order with the confirm last, in place of the two that `type` picks: they share the width evenly, or stack across it, the last on top, when one's text would not fit its share.

`LedgerDialog.show(context, …)` gives `Future<bool?>`: Raises a `LedgerDialog` over the whole app (the app's root navigator, `LedgerHost.navigatorOf`) on ui_core's `RawModalDialogRoute`.

- `BuildContext context`
- `required String title`: Heading on the paper slip.
- `String? body`: Text beneath the heading.
- `List<Widget> children = const []`: Adds widgets after the body text.
- `LedgerDialogType type = LedgerDialogType.confirm`: Acknowledgement, confirmation or destructive decision.
- `String? confirmLabel`: The label on the confirming action.
- `String? cancelLabel`: Sets the text on the dismissing action.

`LedgerDialog.showActions<T>(context, …)` gives `Future<T?>`: Raises a `LedgerDialog` with `actions` as `show` raises one.

- `BuildContext context`
- `required String title`: Heading on the paper slip.
- `required List<LedgerDialogAction> actions`
- `String? body`: Text beneath the heading.
- `List<Widget> children = const []`: Adds widgets after the body text.

## Its pieces

`LedgerDialogAction(label, …)`

- `String label`: The action's text.
- `VoidCallback? onPressed`: What a press does; null draws it out of use in a dialog standing in a page.
- `Object? value`: What `LedgerDialog.showActions` completes with when this action closes it.
- `bool isDefaultAction = false`: Whether it is the action the dialog is for (Save, Send), in the green.
- `bool isDestructiveAction = false`: Whether it cannot be taken back (Discard, Delete), in the vermilion; the dialog opens with the focus on an action that is not.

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
