# Toast or snackbar: `showPixelToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`PixelBanner`](banner.md) for a message that stays.
- [`PixelDialog`](dialog.md) for a question that has to be answered.
- [`PixelSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showPixelToast(context, message, …)` gives `RawToastController`: Shows `message` at the bottom of the screen for `duration`, with an optional button `actionLabel` that calls `onAction`.

- `BuildContext context`: A context under a `PixelToaster` (`PixelApp` puts one over the app).
- `Widget message`: What the toast says: usually a `Text`.
- `Widget? title`: A heading over the message.
- `Widget? actionLabel`: The words on the toast's one key.
- `String? semanticLabel`
- `VoidCallback? onAction`: Called when that key is pressed.
- `Duration? duration`: How long it shows: 4 s, or 10 s with a key.
- `bool persist = false`: Whether it stays until it is closed.

## Its pieces

`PixelToaster(…)`

- `required Widget child`: The app.

Used with it: [`PixelButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => PixelToaster(
    child: Center(
      child: Builder(
        builder: (context) => PixelButton(
          onPressed: () =>
              showPixelToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
