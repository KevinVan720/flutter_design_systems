# Button group: `BrutalButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`BrutalToggleGroup`](toggle-group.md) for options that stay on.
- [`BrutalSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`BrutalButtonGroup(…)`

- `required List<BrutalButtonGroupItem> items`: Zoom commands in reading order.
- `String? semanticLabel`: Names the group for assistive technology.

## Its pieces

`BrutalButtonGroupItem(…)`

- `required VoidCallback? onPressed`: What a press does; null disables the cell.
- `Widget? label`: The text.
- `Widget? icon`: A glyph, before the text when there are any.
- `String? tooltip`: What a screen reader calls a cell of a glyph alone.
- `bool? selected`: Whether the cell is a toggle that is on (true) or off (false): on, it stays text colour with paper words, and a screen reader hears it selected or not.

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
      BrutalButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          BrutalButtonGroupItem(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          BrutalButtonGroupItem(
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
