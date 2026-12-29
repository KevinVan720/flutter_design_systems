# Page indicator dots: `TermPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`TermPagination`](pagination.md) for a long list.
- [`TermSteps`](step-progress.md) for steps that have names.

## How it is made

`TermPageDots(…)`

- `required int count`: Total number of pages.
- `required int index`: Zero-based position of the current page.
- `ValueChanged<int>? onChanged`: Receives the position requested by a dot.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
      TermPageDots(
        count: titles.length,
        index: page,
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
