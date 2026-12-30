# Chips: `PolariscopeChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`PolariscopeTag`](tag.md) for a label that only informs.
- [`PolariscopeSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`PolariscopeTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`PolariscopeChip(…)`

- `required String label`: The chip's words.
- `bool? selected`: Whether a filter chip is on: its face is printed. Null for a plain chip.
- `ValueChanged<bool>? onSelected`: Receives the next value of a filter chip.
- `VoidCallback? onDeleted`: Shows a remove key; called when it is pressed.
- `Widget? icon`: A glyph before the label.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeChip(
        label: 'Saved',
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
