# Button group: `HologramButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`HologramToggleGroup`](toggle-group.md) for options that stay on.
- [`HologramToolbar`](toolbar.md) for a longer set of tools.
- [`HologramSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`HologramButtonGroup(…)`

- `required List<HologramButtonGroupItem> items`: The keys: `HologramButtonGroupItem`s, each with a label, a glyph and a press.
- `bool iconsOnly = false`: Whether the keys show their glyphs only; their labels go to a screen reader.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`HologramButtonGroupItem(…)`

- `required String label`: The label, or the name for a screen reader when the group shows only icons.
- `required VoidCallback? onPressed`: Called on a tap; null disables the button.
- `Widget? icon`: The icon.
- `WidgetStatesController? statesController`: The states of the button, to read or to set.

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class AdjustZoom extends StatefulWidget {
  const AdjustZoom({super.key});

  @override
  State<AdjustZoom> createState() => _AdjustZoomState();
}

class _AdjustZoomState extends State<AdjustZoom> {
  int zoom = 100;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      HologramButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          HologramButtonGroupItem(
            label: 'Zoom out',
            icon: const Icon(LucideIcons.minus),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          HologramButtonGroupItem(
            label: 'Zoom in',
            icon: const Icon(LucideIcons.plus),
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text('Zoom: $zoom%'),
    ],
  );
}
```
