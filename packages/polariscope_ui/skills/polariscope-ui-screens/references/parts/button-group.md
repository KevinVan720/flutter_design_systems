# Button group: `PolariscopeButtonGroup`

A button group joins a few buttons that act on the same thing.

**Use it** for two to four actions that belong together, such as zooming in and out.

**Use instead:**

- [`PolariscopeToggleGroup`](toggle-group.md) for options that stay on.
- [`PolariscopeToolbar`](toolbar.md) for a longer set of tools.
- [`PolariscopeSplitButton`](split-button.md) for one main action and its variants.

## How it is made

`PolariscopeButtonGroup(…)`

- `required List<PolariscopeButtonGroupItem> items`: The keys, in reading order. Up to five show grooves between them.
- `bool iconsOnly = false`: Whether the keys show only their icons (each heard by its label).
- `bool expanded = false`: Whether it fills the width it is given, the keys sharing it.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`PolariscopeButtonGroupItem(…)`

- `required String label`: Its words; with `PolariscopeButtonGroup.iconsOnly`, what a screen reader hears.
- `required VoidCallback? onPressed`: What a press does; null turns the key off.
- `Widget? icon`: An icon before the words.

Used with it: [`PolariscopeIcon`](plastic.md).

## Adjust zoom

Use Out or In to change the zoom by ten percentage points. The current value appears below the controls.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeButtonGroup(
        semanticLabel: 'Zoom',
        iconsOnly: true,
        items: [
          PolariscopeButtonGroupItem(
            icon: const PolariscopeIcon(PolariscopeIcons.minus),
            label: 'Zoom out',
            onPressed: zoom > 10 ? () => setState(() => zoom -= 10) : null,
          ),
          PolariscopeButtonGroupItem(
            icon: const PolariscopeIcon(PolariscopeIcons.plus),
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
