# Pagination: `CivicPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`CivicPageDots`](page-dots.md) for a few pages people swipe through.
- [`CivicScrollArea`](scroll-area.md) for a list that scrolls in its own part of the page.

## How it is made

`CivicPagination(…)`

- `required int pageCount`: Total number of result pages.
- `required int selectedIndex`: Current page, counted from 0.
- `required ValueChanged<int>? onPageChanged`: Receives the requested page.
- `Uri Function(int)? urlOf`: A page's address, by its index from 0 (`(i) => Uri.parse('/streets?page=${i + 1}')`): with it, Previous, Next and the numbers are read as links to their pages (`CivicLink.url`); without it, as buttons that change the page in place.
- `String? previousLabel`: The previous link's words; null says "Previous page" in the reader's language.
- `String? nextLabel`: The next link's words; null says "Next page" in the reader's language.

## Browse result pages

Move between three pages of notes. Each page contains a different title, shown with its page number.

```dart
import 'package:civic_ui/civic_ui.dart';

class BrowseResults extends StatefulWidget {
  const BrowseResults({super.key});
  @override
  State<BrowseResults> createState() => _BrowseResultsState();
}

class _BrowseResultsState extends State<BrowseResults> {
  int page = 0;
  static const titles = ['Field notes', 'Reading list', 'Trip plan'];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 600),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CivicPagination(
          pageCount: titles.length,
          selectedIndex: page,
          onPageChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
