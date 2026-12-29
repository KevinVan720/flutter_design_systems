# Side sheet: `showCivicSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showCivicBottomSheet`](bottom-sheet.md) on a phone.
- [`CivicSplitView`](resizable-panels.md) for two views that are always open.
- [`CivicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCivicSideSheet<T>(…)` gives `Future<T?>`: Slides `builder`'s content in from the page's end (its start with `edge` start) on a sheet the screen's height: the page's surface over a hairline and the soft shadow, its `title` at the top with a Close button at its end, the content scrolling under it, `actions` at its foot over a hairline.

- `required BuildContext context`: Where the sheet is raised from.
- `required WidgetBuilder builder`: Builds what the sheet holds.
- `Widget? title`: Names the sheet, as its heading.
- `List<Widget> actions = const []`: Buttons at the sheet’s foot.
- `RawSheetEdge edge = RawSheetEdge.end`: Which edge it comes from; the end is the reading direction’s.
- `double width = 400`: Its width where there is room.
- `bool isDismissible = true`
- `bool useRootNavigator = true`
- `String? semanticLabel`

Used with it: [`CivicButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:civic_ui/civic_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => CivicButton.secondary(
    expand: false,
    onPressed: () => showCivicSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (context) =>
          const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
