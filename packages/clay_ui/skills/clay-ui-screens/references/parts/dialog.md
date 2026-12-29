# Dialog: `ClayDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`ClayPopover`](popover.md) for a note about one thing on the screen.
- [`showClayBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showClayToast`](toast.md) to say that something is done.

## How it is made

`ClayDialog(…)`

- `required Widget title`: What the dialog asks or says.
- `Widget? icon`: A glyph over the title (an `Icon` or any widget), in the accent's text colour at 24, as Material's `AlertDialog.icon` stands; null, none.
- `Widget? content`: More text under the title.
- `List<ClayDialogAction> actions = const []`: Its keys, the safe one first.

Used with it: [`ClayButton`](button.md), [`ClayDialogAction`](over-the-page.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:clay_ui/clay_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => ClayButton.filled(
    child: Text('View draft details'),
    onPressed: () => showClayDialog(
      context: context,
      builder: (context) => ClayDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          ClayDialogAction(
            label: Text('Done'),
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    ),
  );
}
```
