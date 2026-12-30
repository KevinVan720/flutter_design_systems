# Split button: `CarbonSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`CarbonButton`](button.md) for an action without variants.
- [`CarbonMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`CarbonSplitButton(…)`

- `required Widget label`: The main action's label, on one line (a `Text` takes the label style).
- `required VoidCallback? onPressed`: The main action; null turns the main part off (the menu stays).
- `required List<RawSplitAction> actions`: The menu's actions.
- `String? menuLabel`: The menu part's name to a screen reader.
- `String? semanticLabel`: The main action's name to a screen reader; null: `label`'s text.
- `CarbonStyle? menuStyle`: Overrides for the menu it opens, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style` reads them.

`CarbonSplitButton.primary(…)`: A primary button with `actions` in its menu, for the main action on a screen.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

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
      CarbonSplitButton(
        label: Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          RawSplitAction(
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
