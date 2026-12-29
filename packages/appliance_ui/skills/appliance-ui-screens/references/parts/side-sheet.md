# Side sheet: `showApplianceSideSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showApplianceBottomSheet`](bottom-sheet.md) on a phone.
- [`ApplianceSplitView`](resizable-panels.md) for two views that are always open.
- [`ApplianceDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showApplianceSideSheet<T>(…)` gives `Future<T?>`: Slides an `ApplianceSideSheet` of `title` round `builder`'s content in from the reading end (or start), over the dimmed housing.

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel.
- `List<Widget> footer = const []`
- `RawSheetEdge edge = RawSheetEdge.end`: Places the panel at the reading start or end.
- `double width = 380`: Requested width of the open panel.

Used with it: [`ApplianceButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => ApplianceButton(
    child: Text('File details'),
    onPressed: () => showApplianceSideSheet<void>(
      context: context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
