# Side sheet: `showAntDrawer`

A side sheet opens at the side of the window and keeps the page in place beside it.

**Use it** on a wide window, for the details of an item or a short form.

**Use instead:**

- [`showAntPopup`](bottom-sheet.md) on a phone.
- [`AntSplitter`](resizable-panels.md) for two views that are always open.
- [`showAntModal`](dialog.md) for a question that has to be answered.

## How it is made

`showAntDrawer<T>(…)` gives `Future<T?>`: Opens an `AntDrawer` that slides in from `edge` and shows what `builder` builds.

- `required BuildContext context`: The context of the page it opens over.
- `required WidgetBuilder builder`: Builds what is in it.
- `Widget? title`: Its name, at the top.
- `Widget? extra`: What stands at the end of the title: a button.
- `Widget? footer`: What stands at its foot and does not scroll.
- `String? semanticLabel`
- `AntDrawerEdge edge = AntDrawerEdge.end`: The edge of the window it comes from.
- `double width = 378`: How wide it is on a computer.
- `bool barrierDismissible = true`: Whether a press outside closes it.
- `bool showCloseButton = true`

Used with it: [`AntButton`](icon-button.md).

## Inspect a file

Open File details, read the owner and last edit, then close the panel. Switch to right-to-left text and open it again to see which edge it uses.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class InspectFile extends StatelessWidget {
  const InspectFile({super.key});

  @override
  Widget build(BuildContext context) => AntButton(
    onPressed: () => showAntDrawer<void>(
      context: context,
      title: const Text('File details'),
      builder: (_) => const Text('Owner: Mara Chen\nLast edited: 14 June'),
    ),
    child: const Text('File details'),
  );
}
```
