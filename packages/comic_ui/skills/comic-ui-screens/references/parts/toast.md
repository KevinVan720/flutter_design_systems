# Toast or snackbar: `showComicSnackBar`

A toast says that something is done, and goes away by itself.

**Use it** for news people can miss, such as a saved draft.

**Use instead:**

- [`ComicBanner`](banner.md) for a message that stays.
- [`ComicDialog`](dialog.md) for a question that has to be answered.
- [`ComicSwap`](swap.md) for an answer of a word or two, where it was made.

## How it is made

`showComicSnackBar(context, message, …)` gives `ComicRaised`: Shows `message` as a `ComicSnackBar` for `duration` (null: 4 s, or 10 s with an action, time to reach its key), in the app's one toaster that `ComicHost` holds above the navigator: it stays in sight when the app's place changes, and stands above the shell's tab bar, a page's footer and the keyboard, wherever it was raised from.

- `BuildContext context`
- `String message`: The confirmation shown after a save.
- `String? title`: Optional heading for the notice.
- `ComicTone? tone`
- `String? actionLabel`: Text for an optional action.
- `VoidCallback? onAction`: Handles that action.
- `Duration? duration`: How long a confirmation remains visible.
- `String? dismissLabel`

## Its pieces

`ComicTone`: `info`, `success`, `warning`, `danger`

Used with it: [`ComicButton`](button.md).

## Confirm a save

Press Save draft twice. Each confirmation includes its revision number, so you can see whether this design system stacks, queues or replaces a message.

```dart
import 'package:comic_ui/comic_ui.dart';

class ConfirmSave extends StatefulWidget {
  const ConfirmSave({super.key});
  @override
  State<ConfirmSave> createState() => _ConfirmSaveState();
}

class _ConfirmSaveState extends State<ConfirmSave> {
  int revision = 0;

  @override
  Widget build(BuildContext context) => ComicButton(
    child: Text('Save draft'),
    onPressed: () => showComicSnackBar(context, 'Revision ${++revision} saved'),
  );
}
```
