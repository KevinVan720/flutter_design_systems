# Dialog: `showHologramDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`HologramPopover`](popover.md) for a note about one thing on the screen.
- [`showHologramBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showHologramToast`](toast.md) to say that something is done.

## How it is made

`showHologramDialog<T>(…)` gives `Future<T?>`: Shows `builder`'s dialog over the page: the page dims under the room's dark, and the dialog builds up from its emitter line (a short crossfade under Reduce Motion).

- `required BuildContext context`: Where it opens.
- `required WidgetBuilder builder`: Builds the dialog: usually a `HologramDialog` with a title, content and actions, the main one last.
- `bool? barrierDismissible`: Whether a tap outside closes it.
- `bool isAlert = false`: Whether it asks for a decision: no dismissal by a tap outside, and a screen reader hears it as an alert.
- `String? semanticLabel`: What a screen reader calls it.

Used with it: [`HologramButton`](button.md), [`HologramDialog`](over-the-page.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => HologramButton.primary(
    onPressed: () => showHologramDialog<void>(
      context: context,
      builder: (dialogContext) => HologramDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          HologramButton.primary(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
      ),
    ),
    child: const Text('View draft details'),
  );
}
```
