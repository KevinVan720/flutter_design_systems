# Toast or snackbar: `LedgerToast.show`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`LedgerBanner`](banner.md) for a message that stays.
- [`LedgerDialog`](dialog.md) for a question that has to be answered.
- [`LedgerSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`LedgerToast.show(context, message, …)` gives `void`: Shows `message` for 4 seconds, replacing any toast still showing, its mark wearing `icon` (the check by default).

- `BuildContext context`
- `String message`: The confirmation announced after a save.
- `Widget icon = const Icon(LucideIcons.check)`
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onActionPressed`: Handles that action.

## Its pieces

`LedgerToaster(…)`

- `required Widget child`: The app.

Used with it: [`LedgerButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => LedgerToaster(
    child: Center(
      child: Builder(
        builder: (context) => LedgerButton(
          Text('Save draft'),
          onPressed: () =>
              LedgerToast.show(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
