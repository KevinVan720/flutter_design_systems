# Side sheet: `showBacklitSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showBacklitBottomSheet`](bottom-sheet.md) on a phone.
- [`BacklitSplitView`](resizable-panels.md) for two views that are always open.
- [`showBacklitDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showBacklitSideSheet<T>(…)` gives `Future<T?>`: Shows what `builder` builds on a `BacklitSideSheet` that comes in at `edge`, `width` wide or the window less 56.

- `required BuildContext context`: A context under the app's navigator.
- `required WidgetBuilder builder`: Builds the sheet's content.
- `Widget? title`: The sheet's heading, with a close button beside it.
- `List<Widget> actions = const []`: Buttons at the foot of the sheet.
- `String? semanticLabel`: Names the sheet for a screen reader when it has no title.
- `RawSheetEdge edge = RawSheetEdge.end`: The edge it slides from: the end of the reading direction by default.
- `double width = 380`: The sheet's width.
- `bool barrierDismissible = true`: Whether a tap outside closes it.
- `bool showCloseButton = true`: Whether the close button stands beside the title.

Used with it: [`BacklitButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to RTL and open it again to see which edge it uses.

```dart
import 'package:backlit_ui/backlit_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => BacklitButton(
    onPressed: () => showBacklitSideSheet<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
