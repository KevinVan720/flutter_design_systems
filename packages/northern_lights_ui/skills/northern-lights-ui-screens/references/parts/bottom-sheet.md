# Bottom sheet: `showAuroraBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showAuroraSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showAuroraActionSheet`](action-sheet.md) for a few commands on one item.
- [`showAuroraDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showAuroraBottomSheet<T>(…)` gives `Future<T?>`: Opens an `AuroraSheet` that `builder` builds, and returns what it was closed with.

- `required BuildContext context`: A context inside the app, below its navigator.
- `required WidgetBuilder builder`: Builds the content of the sheet.
- `Widget? title`: The heading, with a close button beside it.
- `List<Widget> actions = const []`: Buttons at the bottom of the sheet.
- `String? semanticLabel`
- `bool barrierDismissible = true`: Whether a tap outside closes the sheet.
- `bool showCloseButton = true`
- `List<double>? snapSizes`: The heights the sheet stops at, as fractions of the screen's height.
- `double maxWidth = 640`: The largest width on a wide screen.
- `double? dialogFrom = 600`

Used with it: [`AuroraButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => AuroraButton(
    onPressed: () => showAuroraBottomSheet<void>(
      context: context,
      title: const Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
