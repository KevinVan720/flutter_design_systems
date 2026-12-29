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
- `FocusNode? focusNode`: An optional focus node for the control; it uses its own when null.
- `bool autofocus = false`: Whether the control takes focus when it first appears.
- `Widget? icon`: The glyph displayed with the content.
- `Widget? leading`: Optional content before the main text.
- `Widget? trailingIcon`: An optional glyph after the label.
- `VoidCallback? onPressed`: Updates the filter when the reader activates the chip.
- `VoidCallback? onDeleted`: Called by the separate delete target when deletion is offered.
- `String? deleteLabel`: The accessible label of the delete target; null uses localizations.
- `bool isEnabled = true`: Whether the control accepts user interaction.
- `bool selected = false`: Whether the saved-items filter is active.
- `bool live = false`: Whether to emphasize the active state with the pigment colour.
- `bool dense = false`: Whether to use the compact chip surface.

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
