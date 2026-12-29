# Button: `GlossButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`GlossLink`](link.md) to take people to another page.
- [`GlossIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`GlossSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`GlossButton(…)`

- `required Widget child`: The widget shown on the control.
- `required VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `Widget? icon`: Adds an icon beside the label.
- `bool isDestructiveAction = false`: Uses the destructive treatment.
- `FocusNode? focusNode`
- `bool autofocus = false`
- `VoidCallback? onLongPress`: Receives a sustained press.

`GlossButton.filled(…)`: The jade gel key: the one action a screen is for.

`GlossButton.text(…)`: Letterpressed words with no key: the least action, a link-like one, and a destructive one where it lives.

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
