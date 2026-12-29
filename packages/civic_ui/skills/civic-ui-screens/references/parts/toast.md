# Toast or snackbar: `CivicToast.show`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`CivicNotificationBanner`](banner.md) for a message that stays.
- [`CivicDialog`](dialog.md) for a question that has to be answered.
- [`CivicSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`CivicToast.show(context, message, …)` gives `void`: Shows `message`, replacing any still showing, for `duration`: null is 6 seconds for a plain word, and 10 seconds for one with an action (`actionLabel`), long enough to reach it.

- `BuildContext context`
- `String message`: The confirmation announced after a save.
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onActionPressed`: Handles that action.
- `Duration? duration`

## Its pieces

`CivicToaster(…)`

- `required Widget child`: The app.

Used with it: [`CivicButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:civic_ui/civic_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => CivicToaster(
    child: Center(
      child: Builder(
        builder: (context) => CivicButton(
          child: Text('Save draft'),
          onPressed: () =>
              CivicToast.show(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
