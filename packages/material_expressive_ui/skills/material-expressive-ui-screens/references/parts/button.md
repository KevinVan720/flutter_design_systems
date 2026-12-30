# Button: `ExpressiveFilledButton`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`ExpressiveLink`](link.md) to take people to another page.
- [`ExpressiveIconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`ExpressiveSplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`ExpressiveFilledButton(…)`

- `required Widget child`: The label.
- `VoidCallback? onPressed`: Called when pressed; null disables the button.
- `bool busy = false`: Whether its action is going on.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size.
- `ExpressiveButtonShape shape = ExpressiveButtonShape.round`: The corners.
- `Widget? icon`: An icon before the label.
- `Widget? leading`: Another widget before the label, in place of `icon`.
- `Widget? trailingIcon`: An icon after the label.
- `bool expand = false`: Whether it fills the available width.
- `String? semanticLabel`: The name for a screen reader; the label when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveFilledButton.tonal(…)`: A tonal button with `child` as its label.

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
