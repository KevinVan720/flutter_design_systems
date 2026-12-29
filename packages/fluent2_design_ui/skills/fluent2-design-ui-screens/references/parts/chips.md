# Chips: `Fluent2InteractionTag`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`Fluent2Tag`](tag.md) for a label that only informs.
- [`Fluent2SegmentedButton`](segmented-control.md) when exactly one is always on.
- [`Fluent2MultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`Fluent2InteractionTag(label, …)`

- `Widget label`: Condition applied by the chip.
- `required VoidCallback? onPressed`: Updates the filter when the reader activates the chip.
- `bool? selected`: Whether the saved-items filter is active.
- `VoidCallback? onDeleted`: What the secondary part does (remove the tag); null draws none.
- `Widget? secondary`: A second line under the label (the medium size only).
- `Widget? icon`: The glyph before `label`; null shows none.
- `String? avatar`: A person's name: their avatar before the text.
- `Fluent2TagAppearance appearance = Fluent2TagAppearance.filled`
- `Fluent2TagSize size = Fluent2TagSize.medium`: Fluent's `size`: how large it is drawn.
- `Fluent2TagShape shape = Fluent2TagShape.rounded`: Fluent's `shape`: its corners.
- `String? deleteLabel`: What a screen reader says for the secondary part; null says "Remove `label`".
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`Fluent2TagAppearance`: `filled`, `outline`, `brand`

`Fluent2TagShape`: `rounded`, `circular`

`Fluent2TagSize`: `medium`, `small`, `extraSmall`

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2InteractionTag(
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
