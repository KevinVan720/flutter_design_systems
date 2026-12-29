# Toggle group: `GlossToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`GlossSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`GlossButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`GlossCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`GlossToggleGroup<T>(…)`

- `required List<GlossToggle<T>> toggles`: List and Grid, in reading order.
- `required Set<T> selected`: Current layout.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Receives the new selection.
- `bool multiSelectionEnabled = true`: Whether any number may be on; false makes it one choice of several.
- `bool emptySelectionAllowed = true`: Whether every toggle may be off at once.
- `bool iconsOnly = false`: Whether the toggles show their glyphs only.
- `String? semanticLabel`: Names the group.

## Its pieces

`GlossToggle<T>(…)`

- `required T value`: What choosing it means.
- `required Widget label`: What it says; with `GlossToggleGroup.iconsOnly`, what a screen reader says.
- `String? semanticLabel`: Spoken name for content that has no plain text.
- `Widget? icon`: Its glyph: an `Icon` (sized and coloured by the toggle), an SVG, a painted mark.
- `bool enabled = true`: Whether it can be pressed.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossToggleGroup<String>(
        semanticLabel: 'Layout',
        toggles: const [
          GlossToggle(value: 'List', label: Text('List')),
          GlossToggle(value: 'Grid', label: Text('Grid')),
        ],
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
