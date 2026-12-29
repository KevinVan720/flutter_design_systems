# Toast or snackbar: `showStudioToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`StudioBanner`](banner.md) for a message that stays.
- [`StudioDialog`](dialog.md) for a question that has to be answered.
- [`StudioSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showStudioToast(context, message, …)` gives `RawToastController`: Shows a toast saying `message` from the nearest `StudioToaster`: what just happened, with an optional `actionLabel` and `onAction` (Undo).

- `BuildContext context`
- `String message`: The confirmation shown after a save.
- `String? title`: Optional heading for the notice.
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onAction`: Handles that action.
- `Duration? duration = const Duration(seconds: 4)`: How long a confirmation remains visible.

## Its pieces

`StudioToaster(…)`

- `required Widget child`: The app.

Used with it: [`StudioButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:studio_ui/studio_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => StudioToaster(
    child: Center(
      child: Builder(
        builder: (context) => StudioButton(
          Text('Save draft'),
          onPressed: () =>
              showStudioToast(context, 'Revision ${++revision} saved'),
        ),
      ),
    ),
  );
}
```
