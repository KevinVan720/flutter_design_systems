# Button: `StudioButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`StudioLink`](link.md) to take people to another page.
- [`StudioIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`StudioSplitKey`](split-button.md) for an action that comes in a few variants.

## How it is made

`StudioButton(label, …)`

- `Widget label`: Legend on the key.
- `required VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `Widget? icon`: Adds an icon beside the legend.
- `bool isDestructiveAction = false`: Applies the destructive action treatment.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.
- `VoidCallback? onLongPress`: Optional alternate action for a held press.

`StudioButton.lit(…)`: A screen's one main action: a graphite key, its legend and lamp lit.

`StudioButton.text(…)`: A quiet action: its legend on the metal with no cap; a press shows the recess under it.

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
