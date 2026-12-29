# Toast or snackbar: `showHologramToast`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`HologramBanner`](banner.md) for a message that stays.
- [`showHologramDialog`](dialog.md) for a question that has to be answered.
- [`HologramSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showHologramToast(context, message, …)` gives `RawToastController`: Shows a toast of `message` over the page: it builds up from its emitter line, and goes after `duration` (4 s, or 10 s with an action) unless `persist`.

- `BuildContext context`: Where it shows: under a `HologramToaster`, which `HologramApp` puts round every page.
- `Widget message`: Its words.
- `Widget? title`: A line over the words.
- `Widget? actionLabel`: The words of its one action.
- `String? semanticLabel`
- `VoidCallback? onAction`: What the action does.
- `HologramTone? tone`: A status its light speaks in.
- `Duration? duration`: How long it stays; longer with an action.
- `bool persist = false`: Whether it stays until it is closed.

## Its pieces

`HologramToaster(…)`

- `required Widget child`: What the toasts float over.

`HologramTone`: `info`, `success`, `warning`, `danger`

Used with it: [`HologramButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});

  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => HologramToaster(
    child: Center(
      child: Builder(
        builder: (context) => HologramButton(
          onPressed: () =>
              showHologramToast(context, Text('Revision ${++revision} saved')),
          child: const Text('Save draft'),
        ),
      ),
    ),
  );
}
```
