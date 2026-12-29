# Bottom sheet: `showClayBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showClaySideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showClayActionSheet`](action-sheet.md) for a few commands on one item.
- [`ClayDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showClayBottomSheet<T>(…)` gives `Future<T?>`: Shows a Clay sheet: a slab of clay floating up from the foot of the screen (edge to edge on a phone, its top corners at the extra-large step), a grip pressed into its top, its `title` and a close ball, `builder`'s content under them and `footerBuilder`'s keys at its foot.

- `required BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `String? title`: Heading at the top of the panel.
- `WidgetBuilder? footerBuilder`
- `double? dialogFrom = 600`

Used with it: [`ClayButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:clay_ui/clay_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => ClayButton(
    child: Text('Delivery note'),
    onPressed: () => showClayBottomSheet<void>(
      context: context,
      title: 'Delivery note',
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
```
