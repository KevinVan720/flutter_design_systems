# Toggle group: `HologramToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`HologramSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`HologramButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`HologramCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`HologramToggleGroup<T>(…)`

- `required List<HologramToggleOption<T>> options`: The options: `HologramToggleOption`s, each a value with its label and glyph.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the values on after a press; null turns the group off.
- `bool multiSelectionEnabled = true`: Whether more than one can be on.
- `bool emptySelectionAllowed = true`: Whether none may be on.
- `bool iconsOnly = false`: Whether the options show their glyphs only.
- `String? semanticLabel`: What a screen reader calls the group.

## Its pieces

`HologramToggleOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: The label, or the name for a screen reader when the group shows only icons.
- `Widget? icon`: The icon.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      HologramToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          HologramToggleOption(
            value: 'List',
            label: 'List',
            icon: Icon(LucideIcons.list),
          ),
          HologramToggleOption(
            value: 'Grid',
            label: 'Grid',
            icon: Icon(LucideIcons.layoutGrid),
          ),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
