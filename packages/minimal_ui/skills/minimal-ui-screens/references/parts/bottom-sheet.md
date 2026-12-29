# Bottom sheet: `showMinimalBottomSheet`

A bottom sheet slides up from the bottom of the screen and keeps the page in place behind it.

**Use it** for a short task or a few details that belong to the page, above all on a phone.

**Use instead:**

- [`showMinimalSheet`](side-sheet.md) for details beside the page on a wide window.
- [`showMinimalActionSheet`](action-sheet.md) for a few commands on one item.
- [`MinimalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showMinimalBottomSheet<T>(context, …)` gives `Future<T?>`: Present a transient modal sheet from a control — a picker, a filter, a short create form — over the whole app, on the root navigator.

- `BuildContext context`
- `Widget? title`: Heading at the top of the panel.
- `Widget? subtitle`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `bool floating = true`
- `MinimalSheetAction? leading`
- `MinimalSheetAction? trailing`
- `Widget? accessory`
- `double? dialogFrom = 600`

## Its pieces

`MinimalSheetAction(label, …)`

- `Widget label`: What it says.
- `required VoidCallback? onPressed`: What the button performs; null turns it off.
- `bool isDefaultAction = false`: The confirming register: the accent button rather than the bordered one.

`MinimalSheetAction.cancel(…)`: The dismissive action, saying `label`: it closes the sheet, as `Navigator.maybePop` does. Without `onPressed`, `isDefaultAction`.

Used with it: [`MinimalButton`](button.md).

## Read a delivery note

Open Delivery note to read where the parcel will be left. Close the sheet to return to the page.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class ReadDeliveryNote extends StatelessWidget {
  const ReadDeliveryNote({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('Delivery note'),
    onPressed: () => showMinimalBottomSheet<void>(
      context,
      title: Text('Delivery note'),
      builder: (_) => const Text('Leave the parcel at the side door.'),
    ),
  );
}
```
