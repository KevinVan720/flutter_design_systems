# Chips: `Fluent2InteractionTag`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`Fluent2Tag`](tag.md) for a label that only informs.
- [`Fluent2SegmentedButton`](segmented-control.md) when exactly one is always on.
- [`Fluent2MultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`Fluent2InteractionTag(label, …)`

- `Widget label`: The label.
- `required VoidCallback? onPressed`: Called when pressed.
- `bool? selected`: Whether it is selected; null when it can't be selected.
- `VoidCallback? onDeleted`: Called when the remove button is pressed; null shows none.
- `Widget? secondary`: A second line under the label, only at `Fluent2TagSize.medium`.
- `Widget? icon`: An icon before `label`.
- `String? avatar`: A person's name, to show their avatar before the label.
- `Fluent2TagAppearance appearance = Fluent2TagAppearance.filled`: How strongly it stands out.
- `Fluent2TagSize size = Fluent2TagSize.medium`: The size.
- `Fluent2TagShape shape = Fluent2TagShape.rounded`: The corners.
- `String? deleteLabel`: The name of the remove action for a screen reader; when null, made from the label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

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
