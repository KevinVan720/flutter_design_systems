# Button: `BrutalButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`BrutalLink`](link.md) to take people to another page.
- [`BrutalIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`BrutalSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`BrutalButton(…)`

- `required VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `required Widget child`: The widget shown on the control.
- `Widget? icon`: Adds an icon to the component.
- `bool isDestructiveAction = false`: Uses the destructive treatment for an irreversible action.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.
- `VoidCallback? onLongPress`: Runs an alternate action on a held press.
- `bool busy = false`: Suppresses activation while the action is in progress.

`BrutalButton.filled(…)`: A screen's one main action: a surface in the signal colour.

`BrutalButton.text(…)`: A quiet action: its text on a 2 px rule, no frame and no shadow; a press thickens the rule.

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      BrutalButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```
