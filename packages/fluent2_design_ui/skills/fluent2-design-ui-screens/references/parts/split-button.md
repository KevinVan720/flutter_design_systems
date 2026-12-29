# Split button: `Fluent2SplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`Fluent2Button`](button.md) for an action without variants.
- [`Fluent2Menu`](menu.md) when no variant is wanted more than the others.

## How it is made

`Fluent2SplitButton(…)`

- `required Widget child`: The widget shown on the control.
- `required VoidCallback? onPressed`: Saves the current draft.
- `required List<Fluent2SplitAction> actions`: Supplies the alternate save action.
- `String? menuLabel`: Names the control that opens the alternate action.
- `Fluent2ButtonAppearance appearance = Fluent2ButtonAppearance.secondary`
- `Fluent2ButtonSize size = Fluent2ButtonSize.medium`: Fluent's `size`: how large it is drawn.
- `Widget? icon`: The glyph before `child`; null shows none.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2ButtonSize`: `small`, `medium`, `large`

`Fluent2SplitAction(label, …)`

- `String label`: The menu row's words.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `required VoidCallback? onPressed`: Called when the choice is picked; null disables it.
- `Widget? icon`: The menu row's glyph; null shows none.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2SplitButton(
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          Fluent2SplitAction(
            'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
        child: Text('Save'),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
