# Split button: `BacklitSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`BacklitButton`](button.md) for an action without variants.
- [`BacklitMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`BacklitSplitButton(…)`

- `required String label`: The main action's words.
- `required VoidCallback? onPressed`: The main action; null turns the main button off.
- `required List<RawSplitAction> actions`: The menu's actions.
- `Widget? icon`: An icon before the words.
- `String? menuLabel`: What a screen reader hears for the button that opens the menu.
- `BacklitStyle? menuStyle`: The menu's look over `BacklitThemeData.menuStyle`.

`BacklitSplitButton.primary(…)`: The main action, with a lamp behind it.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitSplitButton(
        label: 'Save',
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          BacklitSplitAction(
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
