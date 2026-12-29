# Toast or snackbar: `showCyberdeckToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`CyberdeckBanner`](banner.md) for a message that stays.
- [`CyberdeckDialog`](dialog.md) for a question that has to be answered.
- [`CyberdeckSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showCyberdeckToast(context, message, …)` gives `RawToastController`: Shows a toast at the foot of the screen: `message` (and a `title`), with an `actionLabel` button calling `onAction`.

- `BuildContext context`: A context under the app’s `CyberdeckToaster`.
- `Widget message`: What the notice says.
- `Widget? title`: A heading over the message, in capitals.
- `Widget? actionLabel`: The label on the notice’s one key.
- `String? semanticLabel`
- `VoidCallback? onAction`: Called when that key is pressed.
- `Duration? duration`: How long the notice shows; null keeps it until it is closed.
- `bool persist = false`

## Its pieces

`CyberdeckToaster(…)`

- `required Widget child`: The app.

Used with it: [`CyberdeckButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => CyberdeckToaster(
    child: Center(
      child: Builder(
        builder: (context) => CyberdeckButton(
          onPressed: () =>
              showCyberdeckToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
