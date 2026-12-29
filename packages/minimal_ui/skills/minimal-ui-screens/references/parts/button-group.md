# Button group: `MinimalButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`MinimalToggleGroup`](toggle-group.md) for options that stay on.
- [`MinimalToolbar`](toolbar.md) for a longer set of tools.
- [`MinimalSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`MinimalButtonGroup(…)`

- `required List<MinimalButtonGroupItem> items`: Zoom commands in reading order.
- `bool expand = false`: Fill the available width, every action an equal share: a phone's column, up to the control measure (`MinimalLayout.controlMax`) from a tablet up.

## Its pieces

`MinimalButtonGroupItem(…)`

- `Widget? label`: What the cell says.
- `Widget? icon`: Its glyph.
- `VoidCallback? onPressed`: Null disables this action alone.
- `String? semanticLabel`: What a screen reader hears for a glyph-only action.
- `bool iconTrails = false`: Whether the glyph follows the text rather than leading them: a Next's chevron trails its word, a Previous's leads it.

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalButtonGroup(
        items: [
          MinimalButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          MinimalButtonGroupItem(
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
