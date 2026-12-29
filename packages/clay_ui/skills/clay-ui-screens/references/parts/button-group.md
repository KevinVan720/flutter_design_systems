# Button group: `ClayButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`ClayToggleGroup`](toggle-group.md) for options that stay on.
- [`ClaySplitButton`](split-button.md) for one main action and its variants.

## How it is made

`ClayButtonGroup(…)`

- `required List<ClayButtonGroupItem> items`: The keys, in order.
- `bool iconsOnly = false`: Whether the keys show their glyphs only (each item needs an icon).
- `String? semanticLabel`: What a screen reader calls the toolbar.

## Its pieces

`ClayButtonGroupItem(…)`

- `required Widget label`: What the key says; with `ClayButtonGroup.iconsOnly`, what a screen reader and the tooltip say.
- `required VoidCallback? onPressed`: What the key does; null disables it.
- `Widget? icon`: The key's glyph, before its text: an `Icon` or any widget, drawn at the key's icon size in its text colour.
- `bool? selected`: Whether the key latches: on (true) it stays pressed into the slab, as a key held down, and a screen reader hears it selected; off (false) it stands at rest.

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:clay_ui/clay_ui.dart';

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
      ClayButtonGroup(
        items: [
          ClayButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          ClayButtonGroupItem(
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
