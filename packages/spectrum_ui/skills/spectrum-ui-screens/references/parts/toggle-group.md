# Toggle group: `SpectrumToggleButtonGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`SpectrumSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`SpectrumActionButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`SpectrumCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`SpectrumToggleButtonGroup<T>(…)`

- `required List<SpectrumToggleOption<T>> options`: The toggles, in reading order. Each is a `SpectrumToggleOption`.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with the values that are on after a press. Null disables the group.
- `bool multiSelectionEnabled = true`: Whether several can be on at once.
- `bool emptySelectionAllowed = true`: Whether all of them can be off.
- `bool iconsOnly = false`: Whether to show only the icons. A screen reader still reads the labels.
- `SpectrumSize size = SpectrumSize.m`: How large they are.
- `SpectrumGroupDensity density = SpectrumGroupDensity.regular`: Apart, or joined in one row with `SpectrumGroupDensity.compact`.
- `Axis direction = Axis.horizontal`: Along the page, or down it.
- `bool quiet = false`: Whether one that is off shows its box only while it is used.
- `bool emphasized = false`: Whether a toggle that is on is blue and not black.
- `bool justified = false`: Whether the toggles share the whole width.
- `SpectrumStaticColor? staticColor`: Their colour on a picture or a coloured ground.
- `String? semanticLabel`: The name of the group, for a screen reader.

## Its pieces

`SpectrumGroupDensity`: `regular`, `compact`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

`SpectrumToggleOption<T>(…)`

- `required T value`: What it stands for.
- `required String label`: Its words; a screen reader's where only the icon shows.
- `Widget? icon`: An icon before the words, or in their place.
- `bool enabled = true`: Whether it can be chosen.

## Choose a layout

Switch between List and Grid. The caption names the active layout.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumToggleButtonGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          SpectrumToggleOption(value: 'List', label: 'List'),
          SpectrumToggleOption(value: 'Grid', label: 'Grid'),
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
