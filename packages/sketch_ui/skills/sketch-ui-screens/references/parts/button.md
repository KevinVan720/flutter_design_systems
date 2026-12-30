# Button: `SketchButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`SketchLink`](link.md) to take people to another page.
- [`SketchIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`SketchSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`SketchButton(…)`

- `required VoidCallback? onPressed`: Called on a press; null turns the key off.
- `required Widget child`: Its text.
- `Widget? icon`: An icon before its text; the bin by default with `isDestructiveAction`.
- `bool isDestructiveAction = false`: Whether it confirms a loss: in the error colour, the bin before its text.
- `bool small = false`: A small key (36 high) for a row or a card's foot.
- `bool expand = false`: Whether it takes the width it is given.
- `FocusNode? focusNode`: Its focus node.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: Its name for a screen reader, when its text is not.

`SketchButton.primary(…)`: A button filled with the accent colour, for the main action of a screen.

`SketchButton.text(…)`: A button without an outline, for less important actions, such as in a row or a toast.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class SaveDraft extends StatefulWidget {
  const SaveDraft({super.key});
  @override
  State<SaveDraft> createState() => _SaveDraftState();
}

class _SaveDraftState extends State<SaveDraft> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 12,
    children: [
      SketchButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      SketchButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```
