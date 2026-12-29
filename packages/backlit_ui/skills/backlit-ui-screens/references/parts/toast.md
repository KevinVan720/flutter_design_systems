# Toast or snackbar: `showBacklitToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`BacklitBanner`](banner.md) for a message that stays.
- [`showBacklitDialog`](dialog.md) for a question that has to be answered.
- [`BacklitSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showBacklitToast(context, message, …)` gives `RawToastController`: Shows `message` for a moment at the foot of the page, and says it to a screen reader.

- `BuildContext context`: A context under a `BacklitToaster` (`BacklitApp` puts one over the app).
- `Widget message`: What the toast says: usually a `Text`.
- `Widget? title`: A heading over the message.
- `Widget? actionLabel`: The words on the toast's one button.
- `String? semanticLabel`: What a screen reader hears in place of the words.
- `VoidCallback? onAction`: Called when that button is pressed.
- `Duration? duration`: How long it shows.
- `bool persist = false`: Whether it stays until it is closed.

## Its pieces

`BacklitToaster(…)`

- `required Widget child`: The app's pages.

Used with it: [`BacklitButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this look stacks, queues or replaces a message.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => BacklitToaster(
    child: Center(
      child: Builder(
        builder: (context) => BacklitButton(
          onPressed: () =>
              showBacklitToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
