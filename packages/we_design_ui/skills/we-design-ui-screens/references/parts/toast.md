# Toast or snackbar: `showWeToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`WeBanner`](banner.md) for a message that stays.
- [`showWeDialog`](dialog.md) for a question that has to be answered.
- [`WeSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showWeToast(context, message, …)` gives `RawToastController`: Shows `message` for a moment on a dark square over the page, and says it to a screen reader.

- `BuildContext context`: A context under a `WeToaster` (`WeApp` puts one over the app).
- `Widget message`: What the toast says: usually a `Text`.
- `Widget? icon`: A sign over its words, such as `WeIcon(WeIcons.doneFilled)`.
- `Widget? title`: A heading over the message.
- `Widget? actionLabel`: The words on the toast's one button.
- `String? semanticLabel`: What a screen reader hears in place of the words.
- `VoidCallback? onAction`: Called when that button is pressed.
- `Duration? duration`: How long it shows.
- `bool persist = false`: Whether it stays until it is closed.

## Its pieces

`WeToaster(…)`

- `required Widget child`: The app's pages.

Used with it: [`WeButton`](button.md), [`WeIcon`](page.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => WeToaster(
    child: Center(
      child: Builder(
        builder: (context) => WeButton(
          onPressed: () => showWeToast(
            context,
            Text('Revision ${++revision} saved'),
            icon: const WeIcon(WeIcons.doneFilled),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
