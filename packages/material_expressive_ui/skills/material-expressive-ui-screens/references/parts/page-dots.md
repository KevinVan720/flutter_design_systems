# Page indicator dots: `ExpressivePageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`ExpressivePagination`](pagination.md) for a long list.
- [`ExpressiveStepProgress`](step-progress.md) for steps that have names.

## How it is made

`ExpressivePageDots(…)`

- `required int pageCount`: Total number of pages.
- `required int page`: Zero-based position of the current page.
- `ValueChanged<int>? onChanged`: Receives the position requested by a dot.
- `String? semanticLabel`: What a screen reader calls the indicator ("Page n of count" follows).

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressivePageDots(
        pageCount: titles.length,
        page: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
