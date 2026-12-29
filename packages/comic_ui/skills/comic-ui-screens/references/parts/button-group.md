# Button group: `ComicButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`ComicToggleGroup`](toggle-group.md) for options that stay on.
- [`ComicSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`ComicButtonGroup(…)`

- `required List<ComicButtonGroupItem> items`: Zoom commands in reading order.
- `String? semanticLabel`: Names the group for assistive technology.

## Its pieces

`ComicButtonGroupItem(label, …)`

- `String label`: Its text, and its name for a screen reader.
- `Widget? labelWidget`: The label as a widget, drawn in its place: a `Text` is lettered as the string is; any other widget is laid out as given.
- `Widget? icon`: An optional glyph before the text.
- `VoidCallback? onPressed`: Called when pressed; null disables this one.
- `bool iconOnly = false`: Shows the glyph alone (give it an `icon`).
- `bool? selected`: Whether the action stays on (bold, italic): on (true) it takes the toggle group's chosen fill and a screen reader hears it selected; off (false) it stands plain.

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicButtonGroup(
        semanticLabel: 'Zoom',
        items: [
          ComicButtonGroupItem(
            'Out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          ComicButtonGroupItem(
            'In',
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
