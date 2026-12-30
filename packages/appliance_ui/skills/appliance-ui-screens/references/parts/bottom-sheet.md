# Bottom sheet: `showApplianceBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showApplianceSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showApplianceActionSheet`](action-sheet.md) for a few commands on one item.
- [`ApplianceDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showApplianceBottomSheet<T>(…)` gives `Future<T?>`: Shows an `ApplianceSheet` with `title`, a close button and the content of `builder`, as `showApplianceSheet` does.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The title of the sheet.
- `List<Widget> footer = const []`: The buttons at the bottom of the sheet.
- `bool barrierDismissible = true`: Whether a press outside closes the sheet.
- `double? dialogFrom = 600`: The width of the window from which the sheet is a dialog in the middle; null keeps it at the bottom.

Used with it: [`ApplianceButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ApplianceButton(
    child: Text('Delivery note'),
    onPressed: () => showApplianceBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
```
