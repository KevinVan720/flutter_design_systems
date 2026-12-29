# Bottom sheet: `showCivicBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showCivicSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showCivicActionSheet`](action-sheet.md) for a few commands on one item.
- [`CivicDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showCivicBottomSheet<T>(…)` gives `Future<T?>`: Raises `builder`'s content from the foot of the screen on a sheet: the page's surface on a hairline and the soft shadow, its top corners rounded as a card's, a grabber over its `title` and a Close button at the title's end, the content under them scrolling, `actions` at its foot over a hairline. ui_core's `RawBottomSheetRoute`, Civic's painting.

- `required BuildContext context`: Where the sheet is raised from.
- `required WidgetBuilder builder`: Builds what the sheet holds.
- `Widget? title`: Names the sheet, as its heading.
- `List<Widget> actions = const []`: Buttons at the sheet’s foot.
- `List<double>? snapSizes`: The heights the sheet rests at, as shares of the screen.
- `double? initialSize`
- `bool isDismissible = true`: Whether a tap on the scrim closes it.
- `bool enableDrag = true`
- `bool showClose = true`
- `bool useRootNavigator = true`
- `String? semanticLabel`
- `double? dialogFrom = 600`

Used with it: [`CivicButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:civic_ui/civic_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => CivicButton.secondary(
    expand: false,
    onPressed: () => showCivicBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (context) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
