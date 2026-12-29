# Dialog: `showBacklitDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`BacklitPopover`](popover.md) for a note about one thing on the screen.
- [`showBacklitBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showBacklitToast`](toast.md) to say that something is done.

## How it is made

`showBacklitDialog<T>(…)` gives `Future<T?>`: Opens the `BacklitDialog` that `builder` builds over a dimmed page, and gives what it is closed with.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the dialog: usually a `BacklitDialog` with a title, content and actions.
- `bool? barrierDismissible`: Whether a tap outside closes it; null: yes, unless `isAlert`.
- `bool isAlert = false`: Whether it is an alert a person must answer.
- `String? semanticLabel`: Names the dialog for a screen reader.

Used with it: [`BacklitButton`](button.md), [`BacklitDialog`](over-the-page.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => BacklitButton.primary(
    onPressed: () => showBacklitDialog<void>(
      context: context,
      builder: (dialogContext) => BacklitDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          BacklitButton.primary(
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
