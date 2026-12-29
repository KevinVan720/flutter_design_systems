# Dialog: `showPolariscopeDialog`

A dialog puts one message or decision in front of the screen, which waits until it is closed.

**Use it** when the app needs an answer before anything else, such as before deleting a file.

**Use instead:**

- [`PolariscopePopover`](popover.md) for a note about one thing on the screen.
- [`showPolariscopeBottomSheet`](bottom-sheet.md) for a short task or a few details, above all on a phone.
- [`showPolariscopeToast`](toast.md) to say that something is done.

## How it is made

`showPolariscopeDialog<T>(…)` gives `Future<T?>`: Shows `builder`'s dialog over the page: the page dims and the plate is set down.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the dialog: usually a `PolariscopeDialog` with a title, content and actions.
- `bool? barrierDismissible`: Whether a tap outside closes it; null: yes, unless `isAlert`.
- `bool isAlert = false`: Whether it is an alert a person must answer.
- `String? semanticLabel`: Names the dialog for a screen reader.

## Its pieces

`PolariscopeDialog(…)`

- `Widget? title`: Its title, usually a `Text`.
- `Widget? content`: What it says.
- `List<Widget> actions = const []`: Its buttons; they stack when a row would not fit.
- `double maxWidth = 400`: Its widest: 400, a message's measure.

Used with it: [`PolariscopeButton`](button.md).

## Read draft details

Open the details and dismiss the dialog to return to its trigger. Changing the theme closes the dialog so you can reopen it in the new palette.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class DraftDetails extends StatelessWidget {
  const DraftDetails({super.key});

  @override
  Widget build(BuildContext context) => PolariscopeButton.primary(
    onPressed: () => showPolariscopeDialog<void>(
      context: context,
      builder: (dialogContext) => PolariscopeDialog(
        title: const Text('Draft details'),
        content: const Text('Only visible to you until you publish'),
        actions: [
          PolariscopeButton.primary(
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
