# Toast or snackbar: `showApplianceToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`ApplianceBanner`](banner.md) for a message that stays.
- [`ApplianceDialog`](dialog.md) for a question that has to be answered.
- [`ApplianceSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showApplianceToast(context, message, …)` gives `RawToastController`: Shows a toast saying `message` from the nearest `ApplianceToaster`: what just happened, with an optional `actionLabel` and `onAction` (Undo).

- `BuildContext context`
- `String message`: The confirmation shown after a save.
- `String? title`: Optional heading for the notice.
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onAction`: Handles that action.
- `Duration? duration`: How long a confirmation remains visible.
- `bool persist = false`

## Its pieces

`ApplianceToaster(…)`

- `required Widget child`: The app.

Used with it: [`ApplianceButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ApplianceToaster(
    child: Center(
      child: Builder(
        builder: (context) => ApplianceButton(
          child: Text('Save draft'),
          onPressed: () =>
              showApplianceToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
