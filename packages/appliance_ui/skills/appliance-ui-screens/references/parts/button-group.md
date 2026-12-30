# Button group: `ApplianceToolbar`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`ApplianceToggleGroup`](toggle-group.md) for options that stay on.
- [`ApplianceSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`ApplianceToolbar(…)`

- `required List<Widget> children`: Zoom commands in reading order.
- `String? semanticLabel`: Names the group for assistive technology.
- `Axis direction = Axis.horizontal`: Whether the buttons stand in a row or a column.

Used with it: [`ApplianceIconButton`](icon-button.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceToolbar(
        semanticLabel: 'Zoom',
        children: [
          ApplianceIconButton(
            icon: const Icon(LucideIcons.minus),
            semanticLabel: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          ApplianceIconButton(
            icon: const Icon(LucideIcons.plus),
            semanticLabel: 'Zoom in',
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
