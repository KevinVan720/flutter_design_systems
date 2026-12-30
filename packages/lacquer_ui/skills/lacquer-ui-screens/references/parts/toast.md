# Toast or snackbar: `showLacquerToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`LacquerBanner`](banner.md) for a message that stays.
- [`LacquerDialog`](dialog.md) for a question that has to be answered.
- [`LacquerSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showLacquerToast(context, message, …)` gives `RawToastController`: Shows `message` at the bottom of the screen, with an optional `title` and a button `actionLabel` that calls `onAction`.

- `BuildContext context`: A context under the app’s `CyberdeckToaster`.
- `String message`: What the notice says.
- `String? title`: A heading over the message, in capitals.
- `String? actionLabel`: The label on the notice’s one key.
- `VoidCallback? onAction`: Called when that key is pressed.
- `Duration? duration = const Duration(seconds: 4)`: How long the notice shows; null keeps it until it is closed.

## Its pieces

`LacquerToaster(…)`

- `required Widget child`: The app.

Used with it: [`LacquerButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => LacquerToaster(
    child: Center(
      child: Builder(
        builder: (context) => LacquerButton(
          onPressed: () =>
              showLacquerToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
