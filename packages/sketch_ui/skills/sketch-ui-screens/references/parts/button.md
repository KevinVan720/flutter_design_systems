# Button: `SketchButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`SketchLink`](link.md) to take people to another page.
- [`SketchIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`SketchSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`SketchButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `required Widget child`: The label, usually a `Text`.
- `Widget? icon`: An icon before the label; a bin by default with `isDestructiveAction`.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting; the button then has the danger colour.
- `bool small = false`: Whether the button is lower, 36 instead of 44, for a row or a card.
- `bool expand = false`: Whether it fills the available width.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader, if the label isn't enough.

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
