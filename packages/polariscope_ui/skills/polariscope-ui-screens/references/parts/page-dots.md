# Page indicator dots: `PolariscopePageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`PolariscopePagination`](pagination.md) for a long list.
- [`PolariscopeStepProgress`](step-progress.md) for steps that have names.

## How it is made

`PolariscopePageDots(…)`

- `required int pageCount`: How many pages.
- `required int page`: The current page, from 0.
- `ValueChanged<int>? onPageChanged`: Called with the page a dot goes to; null leaves the dots to show the page alone.
- `String Function(int, int)? pageLabel`: What a screen reader calls a page's dot ('Slide 2 of 5' by default).

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopePageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
