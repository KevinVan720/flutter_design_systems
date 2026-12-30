# Button: `ClayButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`ClayLink`](link.md) to take people to another page.
- [`ClayIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`ClaySplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`ClayButton(…)`

- `required Widget child`: The label, usually a `Text`.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `VoidCallback? onLongPress`: Called when it is held.

`ClayButton.filled(…)`: A button in the accent colour, for the main action of a screen.

`ClayButton.text(…)`: A button without a surface, for less important actions, such as in a row or a toast.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      ClayButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```
