# Side sheet: `showNothingSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showNothingBottomSheet`](bottom-sheet.md) on a phone.
- [`NothingSplitView`](resizable-panels.md) for two views that are always open.
- [`showNothingDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showNothingSideSheet<T>(…)` gives `Future<T?>`: Shows what `builder` builds on a `NothingSideSheet` that comes in at `edge`, `width` wide or the window less 56.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The heading, with a close button beside it.
- `List<Widget> actions = const []`: Buttons at the bottom of the sheet.
- `String? semanticLabel`
- `RawSheetEdge edge = RawSheetEdge.end`: The side the sheet slides in from. By default the right, or the left in a right-to-left language.
- `double width = 380`: The width of the sheet.
- `bool barrierDismissible = true`
- `bool showCloseButton = true`

Used with it: [`NothingButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => NothingButton(
    onPressed: () => showNothingSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
