# Button group: `BacklitButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`BacklitToggleGroup`](toggle-group.md) for options that stay on.
- [`BacklitToolbar`](toolbar.md) for a longer set of tools.
- [`BacklitSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`BacklitButtonGroup(…)`

- `required List<BacklitButtonGroupItem> items`: The buttons, in reading order.
- `bool iconsOnly = false`: Whether the buttons show only their icons (each heard by its label).
- `bool expanded = false`: Whether it fills the width it is given, the buttons sharing it.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`BacklitButtonGroupItem(…)`

- `required String label`: Its words; a screen reader's where only the icon shows.
- `required VoidCallback? onPressed`: Called on a press; null turns it off.
- `Widget? icon`: An icon before the words, or in their place.

Used with it: [`BacklitIcon`](page.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          BacklitButtonGroupItem(
            icon: const BacklitIcon(BacklitIcons.remove),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          BacklitButtonGroupItem(
            icon: const BacklitIcon(BacklitIcons.add),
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
