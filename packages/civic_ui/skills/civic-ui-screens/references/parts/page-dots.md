# Page indicator dots: `CivicPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`CivicPagination`](pagination.md) for a long list.
- [`CivicStepIndicator`](step-progress.md) for steps that have names.

## How it is made

`CivicPageDots(…)`

- `required int pageCount`: How many pages there are.
- `required int selectedIndex`: The page shown, from 0.
- `ValueChanged<int>? onPageChanged`: Receives the page chosen.
- `String Function(int, int)? pageLabel`: Says a page for a screen reader; null says “Page 2 of 3”.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:civic_ui/civic_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  static const pages = ['Cover', 'Notes', 'Credits'];
  int page = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      Text(pages[page], style: context.civicText.headingM),
      CivicPageDots(
        pageCount: pages.length,
        selectedIndex: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
