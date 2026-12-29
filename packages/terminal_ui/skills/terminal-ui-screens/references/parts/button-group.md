# Button group: `TermButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`TermToggleGroup`](toggle-group.md) for options that stay on.
- [`TermToolbar`](toolbar.md) for a longer set of tools.
- [`TermSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`TermButtonGroup(…)`

- `required List<Widget> children`: Zoom commands in reading order.
- `String? semanticLabel`: Names the group for assistive technology.

Used with it: [`TermButton`](button.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermButtonGroup(
        semanticLabel: 'Zoom',
        children: [
          TermButton(
            label: Text('Out'),
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          TermButton(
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
