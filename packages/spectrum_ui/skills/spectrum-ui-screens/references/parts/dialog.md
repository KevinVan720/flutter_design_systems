# Dialog: `showSpectrumDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`SpectrumPopover`](popover.md) for a note about one thing on the screen.
- [`showSpectrumBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showSpectrumToast`](toast.md) to say that something is done.

## How it is made

`showSpectrumDialog<T>(…)` gives `Future<T?>`: Opens the `SpectrumDialog` that `builder` builds over a darkened page, and gives what it is closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the dialog, usually a `SpectrumDialog` with a title, content and actions.
- `bool barrierDismissible = false`: Whether a press outside closes the dialog. By default it does not.
- `String? semanticLabel`: The name of the dialog, for a screen reader.

## Its pieces

`SpectrumButtonVariant`: `primary`, `secondary`, `accent`, `negative`, `premium`, `genai`

`SpectrumDialog(…)`

- `required Widget title`: What it is about.
- `Widget? header`: Words at the end of the title's line.
- `Widget? image`: A picture over the whole width at its top.
- `Widget? content`: What it says, or the form.
- `Widget? footer`: What stands before the buttons: a check box, a note.
- `List<Widget> actions = const []`: Its buttons, the main one last.
- `SpectrumDialogSize size = SpectrumDialogSize.m`: How wide it is.
- `bool isDismissible = false`: Whether a cross closes it, in place of the `actions`.

Used with it: [`SpectrumButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => SpectrumButton(
    onPressed: () => showSpectrumDialog<void>(
      context: context,
      builder: (dialogContext) => SpectrumDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          SpectrumButton(
            variant: SpectrumButtonVariant.accent,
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
