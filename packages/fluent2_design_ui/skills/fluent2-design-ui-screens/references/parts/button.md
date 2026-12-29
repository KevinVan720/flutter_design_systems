# Button: `Fluent2Button`

A button runs an action on the current screen.

**Use it** for what people do here, named with a verb, such as Save a draft.

**Use instead:**

- [`Fluent2Link`](link.md) to take people to another page.
- [`Fluent2IconButton`](icon-button.md) where there is no room for words and everyone knows the symbol.
- [`Fluent2SplitButton`](split-button.md) for an action that comes in a few variants.

## How it is made

`Fluent2Button(…)`

- `required Widget child`: The widget shown on the control.
- `required VoidCallback? onPressed`: Runs the action. Pass null to disable it.
- `Fluent2ButtonAppearance appearance = Fluent2ButtonAppearance.secondary`: Applies the primary, secondary or another Fluent appearance.
- `Fluent2ButtonSize size = Fluent2ButtonSize.medium`: Selects the component’s size.
- `Fluent2ButtonShape? shape`: Overrides the theme’s button shape.
- `Widget? icon`: Adds an icon to the component.
- `Fluent2IconPosition iconPosition = Fluent2IconPosition.before`: Places the icon before or after the label.
- `bool expand = false`: Allows the control to fill the available width.
- `bool danger = false`: Whether it loses something (Delete, Discard): a primary on danger's solid, any other appearance in danger's text colour.
- `String? semanticLabel`: Supplies an accessible name.
- `FocusNode? focusNode`: Supplies the FocusNode owned by the caller.
- `bool autofocus = false`: Requests keyboard focus when the control first appears.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2ButtonShape`: `rounded`, `circular`, `square`

`Fluent2ButtonSize`: `small`, `medium`, `large`

`Fluent2IconPosition`: `before`, `after`

## Save a draft

Save the draft, then reset the example to try the action again.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2Button(
        appearance: Fluent2ButtonAppearance.primary,
        onPressed: saved ? null : () => setState(() => saved = true),
        child: Text(saved ? 'Draft saved' : 'Save draft'),
      ),
      Fluent2Button(
        onPressed: saved ? () => setState(() => saved = false) : null,
        child: Text('Reset'),
      ),
    ],
  );
}
```
