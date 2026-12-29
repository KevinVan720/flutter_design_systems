# Page indicator dots: `NeumorphicPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`NeumorphicPagination`](pagination.md) for a long list.
- [`NeumorphicStepProgress`](step-progress.md) for steps that have names.

## How it is made

`NeumorphicPageDots(…)`

- `required int count`: Total number of pages.
- `required int selectedIndex`: Zero-based position of the current page.
- `required String semanticLabel`: The text identifying this item or control.
- `ValueChanged<int>? onChanged`: Receives the position requested by a dot.
- `bool individualTargets = true`: Whether each page has its own target.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(titles[page]),
      const SizedBox(height: 12),
      NeumorphicPageDots(
        count: titles.length,
        selectedIndex: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
