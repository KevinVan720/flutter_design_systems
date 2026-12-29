# Tabs: `Fluent2TabList`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`Fluent2SegmentedButton`](segmented-control.md) for another view of the same content.
- [`Fluent2NavigationBar`](navigation-bar.md) for the main places of an app.
- [`Fluent2Accordion`](accordion.md) for sections people read one below the other.

## How it is made

`Fluent2TabList(…)`

- `required List<Widget> tabs`: Labels in reading order.
- `required int selectedIndex`: Index of the selected tab.
- `ValueChanged<int>? onChanged`: Receives the chosen index.
- `Fluent2TabAppearance appearance = Fluent2TabAppearance.transparent`: Selects the visual appearance of the tabs.
- `Fluent2TabSize size = Fluent2TabSize.medium`: Selects the component’s size.
- `bool vertical = false`: Lays tabs out in a column.
- `String? semanticLabel`: Provides an accessible name for the tab list.

`Fluent2TabList.items(…)`: A tab per `Fluent2Tab` in `items`: words with a glyph, or a tab out of use. Also takes `required List<Fluent2Tab> items`. Without `tabs`.

## Its pieces

`Fluent2Tab(label, …)`

- `String label`: Its text.
- `Widget? labelWidget`: `label` as a widget of the app's own, drawn in its place; `label` still names it (for a screen reader, search and type-ahead).
- `Widget? icon`: A glyph before the text.
- `Widget? selectedIcon`: The glyph while it is the selected tab; null wears `icon`'s filled twin, which it also wears under the pointer.
- `bool enabled = true`: False draws it inert in the disabled text colour.

`Fluent2TabAppearance`: `transparent`, `subtle`, `subtleCircular`, `filledCircular`

`Fluent2TabSize`: `small`, `medium`, `large`

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2TabList(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
