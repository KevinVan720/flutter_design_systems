# Chips: `CarbonChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`CarbonTag`](tag.md) for a label that only informs.
- [`CarbonSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`CarbonTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`CarbonChip(…)`

- `required Widget label`: Its text, on one line (a `Text` takes the label style and fades at the line's end).
- `required bool selected`: Whether it is chosen.
- `required ValueChanged<bool>? onSelected`: Called with the next value; null turns it off.
- `Widget? icon`: A 16 icon before its text (Carbon's `renderIcon`).
- `Widget? avatar`: A small picture before its text (a palette's swatch), 16 across; it replaces `icon`.
- `String? semanticLabel`: Its name to a screen reader; null: `label`'s text.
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
