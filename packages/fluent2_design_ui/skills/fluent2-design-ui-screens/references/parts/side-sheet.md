# Side sheet: `Fluent2Sheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`Fluent2BottomSheet`](bottom-sheet.md) on a phone.
- [`Fluent2Resizable`](resizable-panels.md) for two views that are always open.
- [`Fluent2Dialog`](dialog.md) for a question that has to be answered.

## How it is made

`Fluent2Sheet(…)`

- `required Widget title`: Heading inside the sheet.
- `required Widget child`: Details shown below the heading.
- `List<Widget> actions = const []`: The acts at its foot, the primary last.
- `VoidCallback? onClose`: Handles the close button.

`Fluent2Sheet.show<T>(context, …)` gives `Future<T?>`: Raises a transient sheet over the whole app (the app's root navigator, `Fluent2Host.navigatorOf`): a `Fluent2SheetShell` headed by `title` (none where it is empty), holding `builder`'s parts and `foot`'s acts.

- `BuildContext context`
- `required String title`: Heading inside the sheet.
- `required List<Widget> Function(BuildContext) builder`
- `List<Widget> Function(BuildContext)? foot`
- `bool close = true`

Used with it: [`Fluent2Button`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => Fluent2Button(
    onPressed: () => showFluent2Sheet<void>(
      context,
      builder: (_, close) => Fluent2Sheet(
        title: Text('File details'),
        onClose: close,
        child: const Text('Owner: Mara Chen\nLast edited: 14 June'),
      ),
    ),
    child: Text('File details'),
  );
}
```
