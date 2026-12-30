# Toast or snackbar: `showPolariscopeToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`PolariscopeBanner`](banner.md) for a message that stays.
- [`showPolariscopeDialog`](dialog.md) for a question that has to be answered.
- [`PolariscopeSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showPolariscopeToast(context, message, …)` gives `RawToastController`: Shows `message` for a short time, with an optional button `actionLabel` that calls `onAction`.

- `BuildContext context`: A context under a `PolariscopeToaster` (`PolariscopeApp` puts one over the app).
- `Widget message`: What the toast says: usually a `Text`.
- `Widget? title`: A heading over the message.
- `Widget? actionLabel`: The words on the toast's one key.
- `String? semanticLabel`
- `VoidCallback? onAction`: Called when that key is pressed.
- `Duration? duration`: How long it shows.
- `bool persist = false`: Whether it stays until it is closed.

## Its pieces

`PolariscopeToaster(…)`

- `required Widget child`: The app.

Used with it: [`PolariscopeButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => PolariscopeToaster(
    child: Center(
      child: Builder(
        builder: (context) => PolariscopeButton(
          onPressed: () => showPolariscopeToast(
            context,
            Text('Revision ${++revision} saved'),
          ),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
