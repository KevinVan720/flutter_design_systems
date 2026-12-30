# Dialog: `showStreamlineDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`StreamlinePopover`](popover.md) for a note about one thing on the screen.
- [`showStreamlineBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showStreamlineToast`](toast.md) to say that something is done.

## How it is made

`showStreamlineDialog<T>(…)` gives `Future<T?>`: Shows a `StreamlineDialog`, or whatever `builder` builds, over the darkened page.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the dialog: usually a `StreamlineDialog` with a title, content and actions.
- `bool? barrierDismissible`: Whether a tap outside closes it; null: yes, unless `isAlert`.
- `bool isAlert = false`: Whether it is an alert a person must answer.
- `String? semanticLabel`: Names the dialog for a screen reader.

## Its pieces

`StreamlineDialog(…)`

- `Widget? title`: The title.
- `Widget? content`: The content, which scrolls when it is long.
- `List<Widget> actions = const []`: The buttons, the main action last.
- `double maxWidth = 440`: The largest width. 440 suits a message; give a dialog with a picture or a wide form more.

Used with it: [`StreamlineButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => StreamlineButton.primary(
    onPressed: () => showStreamlineDialog<void>(
      context: context,
      builder: (dialogContext) => StreamlineDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          StreamlineButton.primary(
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
