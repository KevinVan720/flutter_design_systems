# Toggle group: `PixelToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`PixelSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`PixelButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`PixelCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`PixelToggleGroup<T>(…)`

- `required List<PixelToggleOption<T>> options`: The keys.
- `required Set<T> selected`: The keys that are latched down.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the keys now down; null turns the group off.
- `bool multiSelectionEnabled = true`: Whether more than one may be on.
- `bool emptySelectionAllowed = true`: Whether none may be on.
- `bool iconsOnly = false`: Whether the keys show their glyphs alone (each option needs an icon).
- `String? semanticLabel`: The group's name, for a screen reader.

## Its pieces

`PixelToggleOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: Its words; its name to a screen reader when only its glyph shows.
- `Widget? icon`: A glyph before its words: usually a `PixelIcon`.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`PixelGapY`](page.md).

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          PixelToggleOption(value: 'List', label: 'List'),
          PixelToggleOption(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const PixelGapY(6),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
