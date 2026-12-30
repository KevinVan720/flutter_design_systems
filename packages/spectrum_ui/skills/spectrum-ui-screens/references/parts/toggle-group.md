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
- `SpectrumSize size = SpectrumSize.m`: The size.
- `SpectrumGroupDensity density = SpectrumGroupDensity.regular`: Apart, or joined in one row with `SpectrumGroupDensity.compact`.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `bool quiet = false`: Whether a button that is off has a background only on hover.
- `bool emphasized = false`: Whether a toggle that is on is blue and not black.
- `bool justified = false`: Whether the toggles share the whole width.
- `SpectrumStaticColor? staticColor`: White or black, for a button on a picture or a coloured background.
- `String? semanticLabel`: The name of the group, for a screen reader.

## Its pieces

`SpectrumGroupDensity`: `regular`, `compact`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

`SpectrumToggleOption<T>(…)`

- `required T value`: The value it stands for.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.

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
