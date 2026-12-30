# Button: `NeumorphicButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`NeumorphicLink`](link.md) to take people to another page.
- [`NeumorphicIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`NeumorphicSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`NeumorphicButton(…)`

- `required Widget child`: The label, usually a `Text`.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Widget? icon`: An icon before the label; a warning mark by default with `isDestructiveAction`.
- `Widget? leading`: A widget before the label, in place of `icon`.
- `VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `bool wide = false`: Whether it fills the available width; at the bottom of a page, only on a phone.
- `bool busy = false`: Whether the action is going on.
- `bool showBusy = true`: Whether a loading mark shows while it is `busy`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `AlignmentGeometry alignment = AlignmentDirectional.centerStart`: Where the button is in a wider space.
- `NeumorphicButtonSize size = NeumorphicButtonSize.medium`: Its size.
- `bool isDestructiveAction = false`: Whether the action destroys something, such as deleting.

`NeumorphicButton.filled(…)`: A button filled with the accent colour, for the main action of a screen.

`NeumorphicButton.text(…)`: A button without a surface, for less important actions, such as in a row or a toast.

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
