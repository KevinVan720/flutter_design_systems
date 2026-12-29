# Page indicator dots: `GlossPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`GlossPagination`](pagination.md) for a long list.
- [`GlossStepProgress`](step-progress.md) for steps that have names.

## How it is made

`GlossPageDots(…)`

- `required int pageCount`: Total number of pages.
- `required int page`: Zero-based position of the current page.
- `ValueChanged<int>? onPageChanged`: Receives the position requested by a dot.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:gloss_ui/gloss_ui.dart';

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
      GlossPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
