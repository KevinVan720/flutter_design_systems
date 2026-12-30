# Split button: `HyperSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`HyperButton`](button.md) for an action without variants.
- [`HyperMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`HyperSplitButton(…)`

- `required String label`: The text of the main button.
- `required VoidCallback? onPressed`: Called when the main button is pressed. Null disables it.
- `required List<RawSplitAction> actions`: The other actions, shown in the menu.
- `Widget? icon`: An icon before the text.
- `String? menuLabel`: The name of the menu button, for a screen reader.
- `HyperButtonSize size = HyperButtonSize.large`: Its size.
- `HyperStyle? menuStyle`: The style of the menu, over `HyperThemeData.menuStyle`.

`HyperSplitButton.primary(…)`: A main button, in the accent colour.

## Its pieces

`HyperButtonSize`: `large`, `medium`, `small`

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          HyperSplitAction(
            label: 'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}
```
