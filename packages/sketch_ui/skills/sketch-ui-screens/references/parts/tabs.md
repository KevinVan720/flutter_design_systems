# Tabs: `SketchTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`SketchSegmentedButton`](segmented-control.md) for another view of the same content.
- [`SketchNavigationBar`](navigation-bar.md) for the main places of an app.
- [`SketchAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`SketchTabBar<T>(…)`

- `required List<SketchSegment<T>> tabs`: The tabs, in order.
- `required T value`: The chosen tab's value.
- `required ValueChanged<T>? onChanged`: Called with a newly chosen tab's value; null turns the row off.
- `String? semanticLabel`: What a screen reader calls the row.

## Its pieces

`SketchSegment<T>(…)`

- `required T value`: What choosing it chooses.
- `required String label`: Its text.
- `Widget? icon`: A glyph before its text.
- `Widget? badge`: A small count after its text, beside it: a `SketchBadge`, say.
- `String? semanticLabel`: Its name for a screen reader, when its text is not, or not alone: a `badge`'s figure is not heard, so say what it counts here ("Open, 4 tasks").

## Switch sections

Select Overview or Activity to change the content below the tab bar.

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchTabBar<int>(
        tabs: const [
          SketchSegment(value: 0, label: 'Overview'),
          SketchSegment(value: 1, label: 'Activity'),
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
