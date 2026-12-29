# Button: `ExpressiveFilledButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`ExpressiveLink`](link.md) to take people to another page.
- [`ExpressiveIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`ExpressiveSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`ExpressiveFilledButton(…)`

- `required Widget child`: Replaces the default button contents.
- `VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `bool busy = false`: Suppresses activation while the action is in progress.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: Selects the button’s size class.
- `ExpressiveButtonShape shape = ExpressiveButtonShape.round`: Selects the button shape.
- `Widget? icon`: Adds an icon to the component.
- `Widget? leading`: Places a widget before the label.
- `Widget? trailingIcon`: Adds an icon after the label.
- `bool expand = false`: Allows the control to fill the available width.
- `String? semanticLabel`: Supplies an accessible name.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.

`ExpressiveFilledButton.tonal(…)`: A tonal button (Compose `FilledTonalButton`, Flutter's `FilledButton.tonal`).

## Its pieces

`ExpressiveButtonShape`: `round`, `square`

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveFilledButton(
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      ExpressiveOutlinedButton(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```
