# Toast or snackbar: `showRetroDesktopSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`RetroDesktopBanner`](banner.md) for a message that stays.
- [`RetroDesktopDialog`](dialog.md) for a question that has to be answered.
- [`RetroDesktopSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showRetroDesktopSnackBar(context, message, …)` gives `RetroDesktopRaised`: Shows a notice at the foot of the screen in the nearest `RetroDesktopToaster` (`RetroDesktopHost` installs one), replacing the one showing.

- `BuildContext context`
- `String message`: Text in the notice window.
- `String? title`: Optional heading for the notice.
- `RetroDesktopTone tone = RetroDesktopTone.info`
- `String? actionLabel`
- `VoidCallback? onAction`: Handles an optional notice action.
- `String? dismissLabel`
- `Duration? duration`: How long the notice stays open.

## Its pieces

`RetroDesktopTone`: `info`, `success`, `warning`, `danger`

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: RetroDesktopButton(
      Text('Save draft'),
      onPressed: () =>
          showRetroDesktopSnackBar(context, 'Revision ${++revision} saved'),
    ),
  );
}
```
