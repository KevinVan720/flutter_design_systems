# Toast or snackbar: `showNeumorphicSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`NeumorphicBanner`](banner.md) for a message that stays.
- [`NeumorphicDialog`](dialog.md) for a question that has to be answered.
- [`NeumorphicSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showNeumorphicSnackBar(context, …)` gives `NeumorphicRaised`: Shows a short message at the bottom of the screen: for 4 seconds, or for 10 with an action, or longer with a `duration`.

- `BuildContext context`
- `required String message`: The confirmation shown after a save.
- `String? title`: Optional heading for the notice.
- `NeumorphicTone tone = NeumorphicTone.info`
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onAction`: Handles that action.
- `Duration? duration`: How long a confirmation remains visible.
- `double bottom = 0`
- `String? dismissLabel`

## Its pieces

`NeumorphicToaster(…)`

- `required Widget child`: The app.
- `int maxVisible = 3`: How many are visible at once; the others wait.

`NeumorphicTone`: `info`, `success`, `warning`, `danger`

Used with it: [`NeumorphicButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => NeumorphicToaster(
    child: Center(
      child: Builder(
        builder: (context) => NeumorphicButton(
          child: Text('Save draft'),
          onPressed: () => showNeumorphicSnackBar(
            context,
            message: 'Revision ${++revision} saved',
          ),
        ),
      ),
    ),
  );
}
```
