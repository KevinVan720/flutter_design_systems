# Chips: `KeycapChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`KeycapTag`](tag.md) for a label that only informs.
- [`KeycapSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`KeycapTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`KeycapChip(label, …)`

- `Widget label`: Its text.
- `bool selected = false`: Whether it is latched.
- `ValueChanged<bool>? onSelected`: Called with its new state when pressed; null: it does not latch.
- `VoidCallback? onDeleted`: Called by its remove key; no remove key when null.
- `String? deleteLabel`: The remove key's name for a screen reader.
- `String? semanticLabel`: What a screen reader calls it: `label`'s text when it is a `Text`.
- `Widget? icon`: A glyph before the text.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapChip(
        Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
