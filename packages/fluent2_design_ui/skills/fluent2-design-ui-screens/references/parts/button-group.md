# Button group: `Fluent2ToolbarGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`Fluent2ToolbarToggleGroup`](toggle-group.md) for options that stay on.
- [`Fluent2Toolbar`](toolbar.md) for a longer set of tools.
- [`Fluent2SplitButton`](split-button.md) for one main action and its variants.

## How it is made

`Fluent2ToolbarGroup(…)`

- `required List<Fluent2ToolbarItem> items`: Zoom commands in reading order.
- `required String semanticLabel`: Names the group for assistive technology.
- `bool vertical = false`: Whether the items stand one under another.

## Its pieces

`Fluent2ToolbarItem.button(…)`

- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `required Widget icon`: The item's glyph; null for a word-only item.
- `required String label`: The item's words, shown or read as its name.
- `required VoidCallback? onPressed`: Called when the item is pressed; null puts it out of use.
- `bool showLabel = false`: Draws the text after the glyph.

`Fluent2ToolbarItem.toggle(…)`: An on/off command: `checked` wears `checkedIcon` on the subtle selected surface; a press asks `onChanged` for the other state. Also takes `required bool checked`, `required ValueChanged<bool>? onChanged`, `Widget? checkedIcon`. Without `onPressed`.

`Fluent2ToolbarItem.divider(…)`: The hairline between two groups of commands. Without `icon`, `label`, `onPressed`, `showLabel`.

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2ToolbarGroup(
        semanticLabel: 'Zoom',
        items: [
          Fluent2ToolbarItem.button(
            icon: Icon(Fluent2Icons.subtract),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          Fluent2ToolbarItem.button(
            icon: Icon(Fluent2Icons.add),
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
