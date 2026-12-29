# Toast or snackbar: `showStreamlineToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`StreamlineBanner`](banner.md) for a message that stays.
- [`showStreamlineDialog`](dialog.md) for a question that has to be answered.
- [`StreamlineSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showStreamlineToast(context, message, …)` gives `RawToastController`: Shows a toast reading `message` from the nearest `StreamlineToaster`.

- `BuildContext context`: A context under a `StreamlineToaster` (`StreamlineApp` puts one over the app).
- `Widget message`: What the toast says: usually a `Text`.
- `Widget? title`: A heading over the message.
- `Widget? actionLabel`: The words on the toast's one key.
- `String? semanticLabel`
- `VoidCallback? onAction`: Called when that key is pressed.
- `Duration? duration`: How long it shows.
- `bool persist = false`: Whether it stays until it is closed.

## Its pieces

`StreamlineToaster(…)`

- `required Widget child`: The app.

Used with it: [`StreamlineButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => StreamlineToaster(
    child: Center(
      child: Builder(
        builder: (context) => StreamlineButton(
          onPressed: () => showStreamlineToast(
            context,
            Text('Revision ${++revision} saved'),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
