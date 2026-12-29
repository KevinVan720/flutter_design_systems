# Page indicator dots: `StreamlinePageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`StreamlinePagination`](pagination.md) for a long list.
- [`StreamlineStepProgress`](step-progress.md) for steps that have names.

## How it is made

`StreamlinePageDots(…)`

- `required int pageCount`: How many pages: one jewel lamp each.
- `required int page`: The current page, from 0: its lamp is lit.
- `ValueChanged<int>? onPageChanged`: Called with the page a lamp goes to; null leaves the lamps to show the page alone.
- `String Function(int, int)? pageLabel`: What a screen reader calls a page's lamp ('Slide 2 of 5' by default).

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlinePageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
