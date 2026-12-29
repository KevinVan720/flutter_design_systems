# Toast or snackbar: `showTermToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`TermBanner`](banner.md) for a message that stays.
- [`TermDialog`](dialog.md) for a question that has to be answered.
- [`TermSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showTermToast(context, …)` gives `RawToastController`: Shows a toast reading `message` in `tone` under the nearest `TermToaster`, with an action when `actionLabel` and `onAction` are given; it goes after `duration`, never under 4 s, or under 10 s with an action, so it can be read and reached (null: when it is dismissed).

- `BuildContext context`
- `required String message`: The confirmation announced after a save.
- `String? title`
- `TermTone tone = TermTone.neutral`: Selects the notice colour.
- `String? actionLabel`
- `VoidCallback? onAction`
- `Duration? duration = const Duration(seconds: 4)`

## Its pieces

`TermToaster(…)`

- `required Widget child`: The app.

`TermTone`: `neutral`, `info`, `success`, `warning`, `error`

Used with it: [`TermButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => TermToaster(
    child: Center(
      child: Builder(
        builder: (context) => TermButton(
          label: Text('Save draft'),
          onPressed: () => showTermToast(
            context,
            message: 'Revision ${++revision} saved',
            tone: TermTone.success,
          ),
        ),
      ),
    ),
  );
}
```
