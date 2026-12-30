# Toast or snackbar: `showNothingToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`NothingBanner`](banner.md) for a message that stays.
- [`showNothingDialog`](dialog.md) for a question that has to be answered.
- [`NothingSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showNothingToast(context, message, …)` gives `RawToastController`: Shows `message` at the bottom of the page for four seconds, or for ten with an action.

- `BuildContext context`: A context below a `NothingToaster`. `NothingApp` already has one.
- `Widget message`: The text of the toast, usually a `Text`.
- `Widget? title`: A heading above the text.
- `Widget? actionLabel`: The text of the toast's button.
- `String? semanticLabel`
- `VoidCallback? onAction`: Called when that button is pressed.
- `Duration? duration`: How long the toast stays.
- `bool persist = false`: Whether the toast stays until someone closes it.

## Its pieces

`NothingToaster(…)`

- `required Widget child`: The app's pages.

Used with it: [`NothingButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => NothingToaster(
    child: Center(
      child: Builder(
        builder: (context) => NothingButton(
          onPressed: () =>
              showNothingToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
