# Bottom sheet: `showKeycapBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showKeycapSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showKeycapActionSheet`](action-sheet.md) for a few commands on one item.
- [`KeycapDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showKeycapBottomSheet<T>(…)` gives `Future<T?>`: `showKeycapSheet` with a `KeycapSheet` round `builder`'s content, named `title`, with a close key and `footer` keys.

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel.
- `String? semanticLabel`
- `List<Widget> footer = const []`
- `bool barrierDismissible = true`
- `double? dialogFrom = 600`

Used with it: [`KeycapButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:keycap_ui/keycap_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => KeycapButton(
    onPressed: () => showKeycapBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
