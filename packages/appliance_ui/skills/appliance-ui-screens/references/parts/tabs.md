# Tabs: `ApplianceTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`ApplianceSegmentedButton`](segmented-control.md) for another view of the same content.
- [`ApplianceNavigationBar`](navigation-bar.md) for the main places of an app.
- [`ApplianceAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`ApplianceTabBar<T>(…)`

- `required List<ApplianceSegment<T>> tabs`: ApplianceSegment entries with a value and label.
- `required T value`: Value of the selected segment.
- `required ValueChanged<T>? onChanged`: Receives the chosen value.
- `bool? expand`: Controls how the tabs fill their row.
- `String? semanticLabel`: Supplies an accessible name.

## Its pieces

`ApplianceSegment<T>(…)`

- `required T value`: What choosing it sets.
- `required Widget label`: What it says: a `Text` in Appliance's lettering (its text said to a screen reader and measured for the positions' width), or any widget as given.
- `Widget? icon`: A glyph before the text.
- `Widget? badge`: A short figure after the words, beside them: an `ApplianceBadge` counting what is new there, say.
- `String? semanticLabel`: What a screen reader says for it when its text does not name it alone, or when `label` is not a `Text`; null says `label`'s words.

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceTabBar<int>(
        tabs: const [
          ApplianceSegment(value: 0, label: Text('Overview')),
          ApplianceSegment(value: 1, label: Text('Activity')),
        ],
        value: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}
```
