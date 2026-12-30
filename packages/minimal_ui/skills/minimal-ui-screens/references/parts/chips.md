# Chips: `MinimalChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`MinimalTag`](tag.md) for a label that only informs.
- [`MinimalSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`MinimalMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`MinimalChip(label, …)`

- `Widget label`: The label.
- `bool selected = false`: Whether it is on.
- `VoidCallback? onPressed`: Called when pressed; null disables the chip.
- `Widget? icon`: An icon before the label.
- `Widget? leading`: Something before the label in place of `icon`, such as `MinimalStatusIcon(status, size: 14)`.
- `int? count`: A number after the label: how many results the filter has.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalChip(
        Text('Saved'),
        selected: savedOnly,
        onPressed: () => setState(() => savedOnly = !savedOnly),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
