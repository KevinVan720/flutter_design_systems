# Page indicator dots: `WePageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`WePagination`](pagination.md) for a long list.
- [`WeStepProgress`](step-progress.md) for steps that have names.

## How it is made

`WePageDots(…)`

- `required int pageCount`: How many pages there are.
- `required int page`: The open page; the first is 0.
- `ValueChanged<int>? onPageChanged`: Called with the page of a dot that is pressed; null: they only show.
- `String Function(int, int)? pageLabel`: What a screen reader says for a dot, given its page and how many there are.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WePageDots(
        pageCount: titles.length,
        page: page,
        onPageChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
