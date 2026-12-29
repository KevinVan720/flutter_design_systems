# Button group: `GlossButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`GlossToggleGroup`](toggle-group.md) for options that stay on.
- [`GlossSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`GlossButtonGroup(…)`

- `required List<GlossButtonGroupItem> items`: Zoom commands in reading order.
- `bool iconsOnly = false`: Whether the keys show their glyphs only (each item needs an icon).
- `String? semanticLabel`: What a screen reader calls the toolbar.

## Its pieces

`GlossButtonGroupItem(…)`

- `required Widget label`: What the key says; with `GlossButtonGroup.iconsOnly`, what a screen reader and the tooltip say.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `required VoidCallback? onPressed`: What the key does; null disables it.
- `Widget? icon`: The key's glyph, before its text: an `Icon` (sized and coloured by the key), an SVG, a painted mark.
- `bool? selected`: Whether the key latches: on (true) it stays sunk into the trough, as a key held down, and a screen reader hears it selected; off (false) it stands up.

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossButtonGroup(
        items: [
          GlossButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          GlossButtonGroupItem(
            label: Text('In'),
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
