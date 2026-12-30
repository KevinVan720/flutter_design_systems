# Chips: `PixelChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`PixelBadge`](tag.md) for a label that only informs.
- [`PixelSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`PixelTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`PixelChip(…)`

- `required Widget label`: Its words.
- `bool selected = false`: Whether it is chosen: the fill colour and a check.
- `ValueChanged<bool>? onSelected`: Called with its next state when pressed; null shows a plain tag.
- `Widget? icon`: A glyph before the words when not chosen.
- `bool enabled = true`: Whether it can be pressed; a chip turned off is dithered back.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Used with it: [`PixelGapY`](page.md), [`PixelText`](drawn-in-pixels.md).

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelChip(
        label: const Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const PixelGapY(6),
      PixelText(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
