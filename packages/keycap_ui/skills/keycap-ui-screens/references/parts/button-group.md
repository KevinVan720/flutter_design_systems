# Button group: `KeycapToolbar`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`KeycapToggleGroup`](toggle-group.md) for options that stay on.
- [`KeycapSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`KeycapToolbar(…)`

- `required List<Widget> children`: The keys.
- `required String semanticLabel`: The cluster's name, for a screen reader.
- `bool? expand`: Whether the keys share the row's width; by the screen's width when null (below 600 they do).
- `Widget? trailing`: Something set at the row's far end (a word count), only when the keys keep their own widths.
- `RawToolbarOverflowBuilder? overflowBuilder`: Builds a "More" key for the keys that do not fit (a `KeycapMenu` of them, say), given the indexes of the hidden `children`, while the keys keep their own widths and there is no `trailing`; null: the row scrolls along instead.

Used with it: [`KeycapIconButton`](icon-button.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      KeycapToolbar(
        semanticLabel: 'Zoom',
        children: [
          KeycapIconButton(
            icon: const Icon(LucideIcons.minus),
            semanticLabel: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          KeycapIconButton(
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
