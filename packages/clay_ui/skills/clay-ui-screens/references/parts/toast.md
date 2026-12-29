# Toast or snackbar: `showClayToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`ClayBanner`](banner.md) for a message that stays.
- [`ClayDialog`](dialog.md) for a question that has to be answered.
- [`ClaySwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showClayToast(context, message, …)` gives `RawToastController`: Shows a toast reading `message` under the nearest `ClayToaster`, with an action (`actionLabel`, `onAction`) when given.

- `BuildContext context`
- `String message`: The confirmation shown after a save.
- `String? title`: Optional heading for the notice.
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onAction`: Handles that action.
- `Duration? duration`: How long a confirmation remains visible.
- `bool persist = false`

## Its pieces

`ClayToaster(…)`

- `required Widget child`: The app.

Used with it: [`ClayButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:clay_ui/clay_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ClayToaster(
    child: Center(
      child: Builder(
        builder: (context) => ClayButton(
          child: Text('Save draft'),
          onPressed: () =>
              showClayToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
