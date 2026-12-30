# Toast or snackbar: `showCarbonToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`CarbonBanner`](banner.md) for a message that stays.
- [`CarbonDialog`](dialog.md) for a question that has to be answered.
- [`CarbonSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showCarbonToast(context, message, …)` gives `RawToastController`: Shows a short message at the bottom of the screen that goes away by itself after `duration`; null keeps it until it is closed.

- `BuildContext context`: A context under the app’s `CarbonToaster` (`CarbonApp` installs one).
- `String message`: What the notice says.
- `String? title`: A heading over the message.
- `String? caption`: A small line under the message, such as the time.
- `CarbonTone tone = CarbonTone.info`: Carbon’s notification kind: info, success, warning or error (`CarbonTone`).
- `bool lowContrast = false`: Carbon’s low-contrast notification: a light fill with a coloured edge.
- `String? actionLabel`: The label on the notice’s one key.
- `VoidCallback? onAction`: Called when that key is pressed.
- `Duration? duration = const Duration(seconds: 4)`: How long the notice shows; null keeps it until it is closed. A notice with a key stays at least 10 s.

## Its pieces

`CarbonToaster(…)`

- `required Widget child`: Your app.

`CarbonTone`: `neutral`, `info`, `success`, `warning`, `danger`

Used with it: [`CarbonButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => CarbonToaster(
    child: Center(
      child: Builder(
        builder: (context) => CarbonButton(
          onPressed: () =>
              showCarbonToast(context, 'Revision ${++revision} saved'),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
