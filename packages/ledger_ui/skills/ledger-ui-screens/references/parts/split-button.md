# Split button: `LedgerSplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`LedgerButton`](button.md) for an action without variants.
- [`LedgerMenu`](menu.md) when no variant is wanted more than the others.

## How it is made

`LedgerSplitButton(label, …)`

- `Widget label`: Name of the primary action.
- `required VoidCallback? onPressed`: Saves the current draft.
- `required List<RawSplitAction> actions`: Supplies the alternate save action.
- `bool filled = false`: Whether it is green, as `LedgerButton.filled` is.
- `String? menuLabel`: Names the control that opens the alternate action.

## Choose how to save

Choose Save for the current draft. Open the adjacent menu and choose Save a copy to see a different confirmation.

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerSplitButton(
        Text('Save'),
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          LedgerSplitAction(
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
