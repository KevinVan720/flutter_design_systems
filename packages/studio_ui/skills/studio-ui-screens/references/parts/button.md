# Button: `StudioButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`StudioLink`](link.md) to take people to another page.
- [`StudioIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`StudioSplitKey`](split-button.md) for an action that comes in a few variants.

## How it is made

`StudioButton(label, …)`

- `Widget label`: The label, in one line.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something, as deleting; the button is then in the danger colour.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onLongPress`: Called on a long press.

`StudioButton.lit(…)`: A button for the main action of a page: dark grey, with a light and its label in the accent colour.

`StudioButton.text(…)`: A button without a surface, for less important actions.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:studio_ui/studio_ui.dart';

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
      StudioButton.lit(
        Text(saved ? 'Draft saved' : 'Save draft'),
        onPressed: saved ? null : () => setState(() => saved = true),
      ),
      StudioButton(
        Text('Reset'),
        onPressed: saved ? () => setState(() => saved = false) : null,
      ),
    ],
  );
}
```
