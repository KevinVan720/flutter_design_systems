# Dialog: `ExpressiveDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`ExpressivePopover`](popover.md) for a note about one thing on the screen.
- [`showExpressiveBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showExpressiveSnackBar`](toast.md) to say that something is done.

## How it is made

`ExpressiveDialog(…)`

- `Widget? title`: Heading that names the decision.
- `Widget? text`: Plain body text, as an alternative to the content widget.
- `Widget? content`: Supplies a body widget in place of plain text.
- `Widget? icon`: Adds an icon to the component.
- `List<ExpressiveDialogAction> actions = const <ExpressiveDialogAction>[]`: ExpressiveDialogAction entries with labels and results.

Used with it: [`ExpressiveDialogAction`](over-the-page.md), [`ExpressiveFilledButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ExpressiveFilledButton(
    child: Text('View draft details'),
    onPressed: () => showExpressiveDialog<void>(
      context: context,
      builder: (_) => const ExpressiveDialog(
        title: Text('Draft details'),
        text: Text('Only visible to you until you publish'),
        actions: [ExpressiveDialogAction(Text('Done'))],
      ),
    ),
  );
}
```
