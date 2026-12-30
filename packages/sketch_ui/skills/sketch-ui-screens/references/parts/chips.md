# Chips: `SketchChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`SketchTag`](tag.md) for a label that only informs.
- [`SketchSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`SketchTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`SketchChip(…)`

- `required Widget label`: Its text.
- `required bool selected`: Whether it is chosen.
- `required ValueChanged<bool>? onSelected`: Called with the next value; null turns it off.
- `Widget? icon`: An icon before its text, when not chosen.
- `Widget? avatar`: A small picture before its text (a palette's swatch), chosen or not; about 14 across.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchChip(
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
