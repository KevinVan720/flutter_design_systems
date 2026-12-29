# Page indicator dots: `MinimalPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`MinimalPagination`](pagination.md) for a long list.
- [`MinimalStepProgress`](step-progress.md) for steps that have names.

## How it is made

`MinimalPageDots(…)`

- `required int pageCount`: Total number of pages.
- `required int page`: Zero-based position of the current page.
- `ValueChanged<int>? onPageChanged`: Receives the position requested by a dot.
- `double? position`: Where the pages are while they move, in pages (1.5 is half way from the second to the third; past the last it runs on toward the first), so the long dot travels with a swipe instead of jumping when it ends.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalPageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
