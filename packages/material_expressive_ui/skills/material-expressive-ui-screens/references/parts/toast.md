# Toast or snackbar: `showExpressiveSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`ExpressiveBanner`](banner.md) for a message that stays.
- [`ExpressiveDialog`](dialog.md) for a question that has to be answered.
- [`ExpressiveSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showExpressiveSnackBar(context, message, …)` gives `void`: Shows `message` as a snackbar (Material's `ScaffoldMessenger.showSnackBar` with a `SnackBar`, Compose's `SnackbarHostState.showSnackbar`): a transient bottom notification above the shell's bar and action, a screen's docked footer and the keyboard — a confirmation the page does not have to hold — after any snackbar already showing or queued: one shows at a time, in order.

- `BuildContext context`
- `String message`: The confirmation shown after a save.
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onAction`: Handles that action.
- `bool withDismissAction = false`
- `bool actionOnNewLine = false`
- `ExpressiveSnackBarDuration? duration`: How long a confirmation remains visible.

## Its pieces

`ExpressiveSnackBarDuration`: `short`, `long`, `indefinite`

Used with it: [`ExpressiveFilledButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('Save draft'),
    onPressed: () =>
        showExpressiveSnackBar(context, 'Revision ${++revision} saved'),
  );
}
```
