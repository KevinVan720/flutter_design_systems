# Button group: `PixelButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`PixelToggleGroup`](toggle-group.md) for options that stay on.
- [`PixelToolbar`](toolbar.md) for a longer set of tools.
- [`PixelSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`PixelButtonGroup(…)`

- `required List<PixelButtonGroupItem> items`: The keys, joined edge to edge.
- `bool iconsOnly = false`: Shows each key's glyph alone; its label is still read out.
- `String? semanticLabel`: The cluster's name, for a screen reader.

## Its pieces

`PixelButtonGroupItem(…)`

- `required String label`: Its words; with `PixelButtonGroup.iconsOnly`, its name to a screen reader.
- `required VoidCallback? onPressed`: What a press does; null turns it off.
- `Widget? icon`: A glyph before its words: usually a `PixelIcon`.
- `WidgetStatesController? statesController`: Its states, to read them or hold one on.

Used with it: [`PixelGapY`](page.md), [`PixelIcon`](drawn-in-pixels.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          PixelButtonGroupItem(
            icon: const PixelIcon(PixelIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          PixelButtonGroupItem(
            icon: const PixelIcon(PixelIcons.add),
            label: 'Zoom in',
            onPressed: () => setState(() => zoom += 10),
          ),
        ],
      ),
      const PixelGapY(6),
      Text('Zoom: $zoom%'),
    ],
  );
}
```
