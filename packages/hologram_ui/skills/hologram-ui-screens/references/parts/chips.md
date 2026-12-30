# Chips: `HologramChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`HologramSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`HologramMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`HologramChip(…)`

- `required Widget label`: The text.
- `Widget? icon`: An icon before the text.
- `bool selected = false`: Whether the filter is on.
- `ValueChanged<bool>? onSelected`: Called with the new value; null for a tag.
- `HologramTone? tone`: The status whose colour the tag has.
- `FocusNode? focusNode`: The focus node; null creates one.

## Its pieces

`HologramTone`: `info`, `success`, `warning`, `danger`

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramChip(
        label: const Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
