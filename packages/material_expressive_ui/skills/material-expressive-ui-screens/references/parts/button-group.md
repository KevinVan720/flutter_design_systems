# Button group: `ExpressiveButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`ExpressiveToggleGroup`](toggle-group.md) for options that stay on.
- [`ExpressiveFloatingToolbar`](toolbar.md) for a longer set of tools.
- [`ExpressiveSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`ExpressiveButtonGroup(…)`

- `required List<Widget> children`: Zoom commands in reading order.
- `ExpressiveButtonSize size = ExpressiveButtonSize.small`: The size of the buttons in the group: the gap between them (`ButtonGroup*Tokens.BetweenSpace`).
- `bool expand = false`: Share the available width equally between the buttons (Compose's `Modifier.weight(1f)` on each); otherwise each takes its own width.
- `List<double>? weights`: The buttons' shares of the width (`Modifier.weight`), 0 for a button that takes its own width; overrides `expand`.
- `double expandedRatio = ExpressiveButtonGroupBehavior.expandedRatio`: How much a pressed button widens, as a share of its width.

## Its pieces

`ExpressiveButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

Used with it: [`ExpressiveFilledButton`](button.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveButtonGroup(
        children: [
          ExpressiveFilledButton.tonal(
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
            child: Text('Out'),
          ),
          ExpressiveFilledButton.tonal(
            child: Text('In'),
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
