# Button: `GlossButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`GlossLink`](link.md) to take people to another page.
- [`GlossIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`GlossSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`GlossButton(…)`

- `required Widget child`: The label.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something: the text is red, or the whole button when it is `GlossButton.filled`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onLongPress`: Called on a long press.

`GlossButton.filled(…)`: A button in the accent colour, for the one main action on a screen.

`GlossButton.text(…)`: A button without a surface, for the least important action.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      GlossButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```
