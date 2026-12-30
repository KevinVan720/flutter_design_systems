# Chips: `NeumorphicChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`NeumorphicTag`](tag.md) for a label that only informs.
- [`NeumorphicSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`NeumorphicMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`NeumorphicChip(…)`

- `required Widget label`: Condition applied by the chip.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `Widget? icon`: An icon before the label.
- `Widget? leading`: A widget before the label, in place of `icon`.
- `Widget? trailingIcon`: An icon after the label.
- `VoidCallback? onPressed`: Updates the filter when the reader activates the chip.
- `VoidCallback? onDeleted`: Called when its remove button is pressed; null shows none.
- `String? deleteLabel`: The name of the remove button for a screen reader; null uses a text in the user's language.
- `bool isEnabled = true`: Whether it can be used.
- `bool selected = false`: Whether the saved-items filter is active.
- `bool live = false`: Whether the icon has the accent colour, for a chip that isn't selected.
- `bool dense = false`: Whether it is smaller.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      NeumorphicChip(
        label: Text('Saved'),
        selected: savedOnly,
        onPressed: () => setState(() => savedOnly = !savedOnly),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
