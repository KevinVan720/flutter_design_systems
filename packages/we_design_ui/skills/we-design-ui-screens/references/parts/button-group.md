# Button group: `WeButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`WeToggleGroup`](toggle-group.md) for options that stay on.
- [`WeToolbar`](toolbar.md) for a longer set of tools.
- [`WeSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`WeButtonGroup(…)`

- `required List<WeButtonGroupItem> items`: The buttons.
- `bool iconsOnly = false`: Whether an item with an icon shows that alone.
- `bool expanded = false`: Whether they share the whole width.
- `String? semanticLabel`: The group's name for a screen reader.

## Its pieces

`WeButtonGroupItem(…)`

- `required String label`: Its words; a screen reader's where only the icon shows.
- `required VoidCallback? onPressed`: Called on a press; null turns it off.
- `Widget? icon`: An icon before the words, or in their place.

Used with it: [`WeIcon`](page.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          WeButtonGroupItem(
            icon: const WeIcon(WeIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          WeButtonGroupItem(
            icon: const WeIcon(WeIcons.add),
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
