# Toast or snackbar: `showAntMessage`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`AntAlert`](banner.md) for a message that stays.
- [`showAntModal`](dialog.md) for a question that has to be answered.
- [`AntSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showAntMessage(context, message, …)` gives `RawToastController`: Shows `message` at the top of the window, or in the middle of a phone's, and says it to a screen reader.

- `BuildContext context`: The context of the page it shows over.
- `Widget message`: The words, usually a `Text`.
- `AntMessageType type = AntMessageType.info`: What its sign says: something to know, done, a warning, an error, or still under way.
- `Widget? actionLabel`: The words of a button in it, such as Undo.
- `String? semanticLabel`
- `VoidCallback? onAction`: Called when that button is pressed.
- `Duration? duration`: How long it stays.
- `bool persist = false`: Whether it stays until it is closed.

## Its pieces

`AntMessageType`: `info`, `success`, `warning`, `error`, `loading`

Used with it: [`AntButton`](icon-button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => Center(
    child: Builder(
      builder: (context) => AntButton(
        onPressed: () =>
            showAntMessage(context, Text('Revision ${++revision} saved')),
        child: const Text('Save draft'),
      ),
    ),
  );
}
```
