# Chips: `GlassChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`GlassTag`](tag.md) for a label that only informs.
- [`GlassSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`GlassTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`GlassChip(…)`

- `required Widget label`: The label.
- `required bool selected`: Whether it is chosen.
- `required ValueChanged<bool>? onSelected`: Called with the other of `selected` after a tap, Enter or Space.
- `Widget? icon`: Comes before the `label`.
- `Color? tint`: The colour of the glass when it is chosen; the page's accent (`GlassScope.accentOf`) when null.
- `Color? color`: The colour of the `label` and the `icon` when it is chosen; when null, white, or black where a `tint` that lets light through leaves the glass too light for it.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassChip(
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
