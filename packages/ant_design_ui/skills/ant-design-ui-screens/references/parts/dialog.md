# Dialog: `showAntModal`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`AntPopover`](popover.md) for a note about one thing on the screen.
- [`showAntPopup`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showAntMessage`](toast.md) to say that something is done.

## How it is made

`showAntModal<T>(…)` gives `Future<T?>`: Opens the `AntModal` that `builder` builds over a darkened page, and gives what it is closed with.

- `required BuildContext context`: The context of the page it opens over.
- `required WidgetBuilder builder`: Builds the `AntModal`.
- `bool barrierDismissible = true`: Whether a press outside closes it.
- `String? semanticLabel`: Its name for a screen reader, where it has no title.

## Its pieces

`AntButtonType`: `standard`, `primary`, `dashed`, `filled`, `text`, `link`

`AntModal(…)`

- `Widget? title`: What it is about.
- `List<Widget> actions = const []`: Its buttons, the main one last.
- `double width = 520`: How wide it is on a computer.
- `bool closable = true`: Whether a cross closes it.
- `ScrollController? scrollController`: Scrolls `child`; its own when null.
- `required Widget child`: What it says, or the form.

Used with it: [`AntButton`](icon-button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntModal<void>(
      context: context,
      builder: (dialogContext) => AntModal(
        title: const Text('Draft details'),
        actions: [
          AntButton(
            type: AntButtonType.primary,
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Done'),
          ),
        ],
        child: const Text('Only visible to you until you publish'),
      ),
    ),
    child: const Text('View draft details'),
  );
}
```
