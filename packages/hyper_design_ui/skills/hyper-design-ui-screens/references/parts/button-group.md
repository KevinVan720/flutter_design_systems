# Button group: `HyperButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`HyperToggleGroup`](toggle-group.md) for options that stay on.
- [`HyperToolbar`](toolbar.md) for a longer set of tools.
- [`HyperSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`HyperButtonGroup(…)`

- `required List<HyperButtonGroupItem> items`: The buttons, in reading order.
- `bool iconsOnly = false`: Whether to show only the icons. A screen reader still reads the labels.
- `bool expand = false`: Whether the buttons share the whole width.
- `String? semanticLabel`: The name of the group, for a screen reader.

## Its pieces

`HyperButtonGroupItem(…)`

- `required String label`: Its words; a screen reader's where only the icon shows.
- `required VoidCallback? onPressed`: Called on a press; null turns it off.
- `Widget? icon`: An icon before the words, or in their place.

`HyperIcon(icon, …)`

- `HyperIconData icon`: The icon.
- `double? size`: Its size; the `IconTheme`'s when null.
- `Color? color`: Its colour; the `IconTheme`'s when null.
- `double? weight`: How thick its lines are, in the units of its box; 1.75 when null, and finer where a part shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the reader's text size; the `IconTheme`'s when null (in Hyper's own theme, it does).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          HyperButtonGroupItem(
            icon: const HyperIcon(HyperIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          HyperButtonGroupItem(
            icon: const HyperIcon(HyperIcons.add),
            label: 'Zoom in',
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
