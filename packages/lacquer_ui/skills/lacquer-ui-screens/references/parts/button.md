# Button: `LacquerButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`LacquerLink`](link.md) to take people to another page.
- [`LacquerIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`LacquerSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`LacquerButton(…)`

- `required VoidCallback? onPressed`: What a press does; null, the button is off.
- `VoidCallback? onLongPress`: What a long press does.
- `required Widget child`: Its text (a `Text` is set in tracked capitals).
- `Widget? icon`: An icon before the label.
- `bool isDestructiveAction = false`: Whether it destroys something: vermilion.
- `FocusNode? focusNode`: Supplies a focus node owned and disposed by the caller.
- `bool autofocus = false`: Requests focus when the control first appears.
- `String? semanticLabel`: The name a screen reader says, when not its text.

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
