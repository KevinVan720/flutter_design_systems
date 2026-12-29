# Side sheet: `showMinimalSheet`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showMinimalBottomSheet`](bottom-sheet.md) on a phone.
- [`MinimalResizable`](resizable-panels.md) for two views that are always open.
- [`MinimalDialog`](dialog.md) for a question that has to be answered.

## How it is made

`showMinimalSheet<T>(context, …)` gives `Future<T?>`: Shows a `MinimalSheet` from `side` over the whole app, on a dimmed page: it slides in on a spring with no overshoot, settling in about 180 ms (fades, under Reduce Motion), focus moves into it and back to the opener when it closes; Escape, a tap on the scrim, a drag toward its edge or its close button closes it.

- `BuildContext context`
- `required WidgetBuilder builder`: Builds the content inside the sheet.
- `Widget? title`: Heading at the top of the panel.
- `Widget? subtitle`
- `MinimalSide side = MinimalSide.end`: Chooses the reading start or end edge.
- `double width = 380`: Requested width of the open panel.
- `MinimalSheetAction? leading`
- `MinimalSheetAction? trailing`

## Its pieces

`MinimalSheetAction(label, …)`

- `Widget label`: What it says.
- `required VoidCallback? onPressed`: What the button performs; null turns it off.
- `bool isDefaultAction = false`: The confirming register: the accent button rather than the bordered one.

`MinimalSheetAction.cancel(…)`: The dismissive action, saying `label`: it closes the sheet, as `Navigator.maybePop` does. Without `onPressed`, `isDefaultAction`.

`MinimalSide`: `top`, `bottom`, `start`, `end`

Used with it: [`MinimalButton`](button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => MinimalButton(
    child: Text('File details'),
    onPressed: () => showMinimalSheet<void>(
      context,
      title: Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
  );
}
```
