# Bottom sheet: `showLacquerBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showLacquerSideSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showLacquerActionSheet`](action-sheet.md) for a few commands on one item.
- [`LacquerDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showLacquerBottomSheet<T>(…)` gives `Future<T?>`: Raises a `LacquerSheet` round `builder`'s content from the screen's foot, named `title`, with a close button and `footer` buttons.

- `required BuildContext context`: The context the sheet opens over.
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel.
- `List<Widget> footer = const []`: Keys along the sheet’s foot, the main one last.
- `bool barrierDismissible = true`: Allows a press outside the sheet to dismiss it.
- `double? dialogFrom = 600`

Used with it: [`LacquerButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => LacquerButton(
    onPressed: () => showLacquerBottomSheet<void>(
      context: context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
    child: const Text('Delivery note'),
  );
}
```
