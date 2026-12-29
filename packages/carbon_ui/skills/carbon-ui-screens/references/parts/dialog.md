# Dialog: `CarbonDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`CarbonPopover`](popover.md) for a note about one thing on the screen.
- [`showCarbonBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showCarbonToast`](toast.md) to say that something is done.

## How it is made

`CarbonDialog(…)`

- `Widget? title`: The modal's heading (Carbon's `modalHeading`), in `heading-03`.
- `Widget? label`: Carbon's `modalLabel`: a few words over the heading in `label-01`.
- `Widget? content`: What it says; longer than the modal, it scrolls between the heading and the foot. A `Text` keeps off the last fifth, as Carbon's text does.
- `List<Widget> actions = const []`: Its keys, the main one last; they share the 64-high foot.
- `CarbonModalSize size = CarbonModalSize.md`: Carbon's size.
- `VoidCallback? onClose`: Called by the close key; null: the key closes the route.
- `bool showClose = true`: Whether the close key shows.

## Its pieces

`CarbonModalSize`: `xs`, `sm`, `md`, `lg`

Used with it: [`CarbonButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => CarbonButton.primary(
    onPressed: () => showCarbonDialog<void>(
      context: context,
      builder: (dialogContext) => CarbonDialog(
        title: Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          CarbonButton.primary(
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
