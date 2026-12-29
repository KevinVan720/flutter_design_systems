# Toast or snackbar: `showMinimalSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`MinimalBanner`](banner.md) for a message that stays.
- [`MinimalDialog`](dialog.md) for a question that has to be answered.
- [`MinimalSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showMinimalSnackBar(context, message, …)` gives `void`: Transient bottom notification — a confirmation the page does not have to hold, with one optional inline action (the undo pattern).

- `BuildContext context`
- `String message`: The confirmation shown after a save.
- `Widget? icon`
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onAction`: Handles that action.

## Its pieces

`MinimalToaster(…)`

- `required Widget child`: The app.

Used with it: [`MinimalButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => MinimalToaster(
    child: Center(
      child: Builder(
        builder: (context) => MinimalButton(
          child: Text('Save draft'),
          onPressed: () =>
              showMinimalSnackBar(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
