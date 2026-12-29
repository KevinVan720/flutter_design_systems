# Page indicator dots: `Fluent2PageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`Fluent2Pagination`](pagination.md) for a long list.
- [`Fluent2StepProgress`](step-progress.md) for steps that have names.

## How it is made

`Fluent2PageDots(…)`

- `required int count`: Total number of pages.
- `required int selectedIndex`: Zero-based position of the current page.
- `required String semanticLabel`: What a screen reader calls them.
- `ValueChanged<int>? onChanged`: Receives the position requested by a dot.
- `double? position`: Where the pages are, in pages, frame by frame (1.5 is half way from the second page to the third; past the last page it runs on to the first): the pill passes from dot to dot with it, under the finger, instead of stepping to `selectedIndex`.

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2PageDots(
        count: titles.length,
        selectedIndex: page,
        semanticLabel: 'Guide pages',
        onChanged: (next) => setState(() => page = next),
      ),
    ],
  );
}
```
