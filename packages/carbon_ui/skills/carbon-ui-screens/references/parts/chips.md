# Chips: `CarbonChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`CarbonTag`](tag.md) for a label that only informs.
- [`CarbonSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`CarbonTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`CarbonChip(…)`

- `required Widget label`: The label, usually a `Text`.
- `required bool selected`: Whether it is on.
- `required ValueChanged<bool>? onSelected`: Called with the new value; null disables it.
- `Widget? icon`: An icon before the label.
- `Widget? avatar`: Something before the label in place of `icon`, 16 wide and high, such as a picture.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonChip(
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
