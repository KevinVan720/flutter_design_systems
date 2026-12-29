# Button: `NeumorphicButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`NeumorphicLink`](link.md) to take people to another page.
- [`NeumorphicIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`NeumorphicSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`NeumorphicButton(…)`

- `required Widget child`: The widget shown on the control.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `Widget? icon`: The glyph beside the text.
- `Widget? leading`: Places a widget before the label.
- `VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `bool wide = false`: Lets the key take the available width.
- `bool busy = false`: Shows the activity state.
- `bool showBusy = true`: Whether progress is visible while `busy`; false keeps the resting surface.
- `FocusNode? focusNode`: The button's focus, kept while busy.
- `AlignmentGeometry alignment = AlignmentDirectional.centerStart`: Where a hugging surface stands inside a wider slot.
- `NeumorphicButtonSize size = NeumorphicButtonSize.medium`: Selects the size of the raised button.
- `bool isDestructiveAction = false`: Whether the action destroys something: a warning mark stands beside its text when no `icon` is given, the mark reads without colour, and a filled button stands as the plain key (the pigment is the page's one action).

`NeumorphicButton.filled(…)`: THE action: the one pigment-filled button on a screen.

`NeumorphicButton.text(…)`: A quiet text button, in the pigment's colour with no raised surface, for an action that does not need one.

## Its pieces

`NeumorphicButtonSize`: `small`, `medium`, `large`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicButton.filled(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      NeumorphicButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```
