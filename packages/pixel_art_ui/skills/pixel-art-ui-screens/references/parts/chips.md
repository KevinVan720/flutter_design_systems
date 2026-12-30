# Chips: `PixelChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`PixelBadge`](tag.md) for a label that only informs.
- [`PixelSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`PixelTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`PixelChip(…)`

- `required Widget label`: The label.
- `bool selected = false`: Whether it is on.
- `ValueChanged<bool>? onSelected`: Called with the new value; null makes it a label that can't be pressed.
- `Widget? icon`: An icon before the label, shown while it is off.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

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
