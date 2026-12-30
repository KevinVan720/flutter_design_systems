# Dialog: `Fluent2Dialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`Fluent2Popover`](popover.md) for a note about one thing on the screen.
- [`Fluent2BottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showFluent2Toast`](toast.md) to say that something is done.

## How it is made

`Fluent2Dialog(…)`

- `required Widget title`: Heading that names the dialog.
- `Widget? message`: Body text below the heading.
- `Widget? content`: Places custom content below the heading.
- `List<Widget> actions = const []`: Widgets in the action row.

`Fluent2Dialog.show<T>(context, dialog, …)` gives `Future<T?>`: Opens `dialog` over the whole app and returns the value it was closed with; null when the user taps outside or presses Escape.

- `BuildContext context`
- `Widget Function(BuildContext) dialog`
- `bool isAlert = false`

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

Used with it: [`Fluent2Button`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Button(
    appearance: Fluent2ButtonAppearance.primary,
    onPressed: () => showFluent2Dialog<void>(
      context,
      builder: (dialogContext) => Fluent2Dialog(
        title: Text('Draft details'),
        message: Text('Only visible to you until you publish'),
        actions: [
          Fluent2Button(
            appearance: Fluent2ButtonAppearance.primary,
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Done'),
          ),
        ],
      ),
    ),
    child: Text('View draft details'),
  );
}
```
