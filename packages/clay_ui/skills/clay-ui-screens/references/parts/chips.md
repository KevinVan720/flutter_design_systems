# Chips: `ClayChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`ClayTag`](tag.md) for a label that only informs.
- [`ClaySegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ClayTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`ClayChip(…)`

- `required Widget label`: The label.
- `bool selected = false`: Whether a filter is on.
- `ValueChanged<bool>? onSelected`: Called with the new value of a filter.
- `VoidCallback? onPressed`: Called when it is pressed; null for a chip that can't be pressed.
- `VoidCallback? onDeleted`: Called when its remove button is pressed; null shows none.
- `Widget? icon`: An icon before the label.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayChip(
        label: Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
