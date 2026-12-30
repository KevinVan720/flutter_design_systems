# Button: `LacquerButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`LacquerLink`](link.md) to take people to another page.
- [`LacquerIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`LacquerSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`LacquerButton(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `VoidCallback? onLongPress`: Called on a long press.
- `required Widget child`: The label.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `String? semanticLabel`: The name for a screen reader; the label when null.

`LacquerButton.primary(…)`: The button for the main action of a page.

`LacquerButton.text(…)`: A button without a surface, for a less important action.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
      LacquerButton.primary(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      LacquerButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: const Text('Reset'),
      ),
    ],
  );
}
```
