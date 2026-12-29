# Toast or snackbar: `showSpectrumToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`SpectrumInlineAlert`](banner.md) for a message that stays.
- [`showSpectrumDialog`](dialog.md) for a question that has to be answered.
- [`SpectrumSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showSpectrumToast(context, message, …)` gives `RawToastController`: Shows `message` at the foot of the page, and says it to a screen reader.

- `BuildContext context`: A context below a `SpectrumToaster`. `SpectrumApp` already has one.
- `Widget message`: The text of the toast, usually a `Text`.
- `SpectrumToastVariant variant = SpectrumToastVariant.neutral`: Neutral, informative, positive or negative. It sets the icon and the colour.
- `Widget? actionLabel`: The text of the toast's button.
- `String? semanticLabel`
- `VoidCallback? onAction`: Called when that button is pressed.
- `Duration? duration`: How long the toast stays.
- `bool persist = false`: Whether the toast stays until someone closes it.

## Its pieces

`SpectrumToastVariant`: `neutral`, `informative`, `positive`, `negative`

`SpectrumToaster(…)`

- `required Widget child`: The app's pages.

Used with it: [`SpectrumButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;
  @override
  Widget build(BuildContext context) => SpectrumToaster(
    child: Center(
      child: Builder(
        builder: (context) => SpectrumButton(
          onPressed: () =>
              showSpectrumToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
