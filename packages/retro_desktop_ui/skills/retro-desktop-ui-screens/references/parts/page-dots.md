# Page indicator dots: `RetroDesktopPageDots`

Page dots show how many pages a short series has, and which is in view.

**Use them** below a few pages people swipe through.

**Use instead:**

- [`RetroDesktopPagination`](pagination.md) for a long list.
- [`RetroDesktopStepProgress`](step-progress.md) for steps that have names.

## How it is made

`RetroDesktopPageDots(…)`

- `required int count`: Total number of pages.
- `required int selectedIndex`: Zero-based position of the current page.
- `required String semanticLabel`: The visible or accessible name of this part.
- `ValueChanged<int>? onChanged`: Receives the position requested by a dot.

Used with it: [`RetroDesktopSurface`](page.md).

## Browse three pages

Choose a dot to move between Cover, Notes and Credits. The selected mark follows the page title.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class BrowsePages extends StatefulWidget {
  const BrowsePages({super.key});
  @override
  State<BrowsePages> createState() => _BrowsePagesState();
}

class _BrowsePagesState extends State<BrowsePages> {
  int page = 0;
  static const titles = ['Cover', 'Notes', 'Credits'];

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(titles[page]),
        const SizedBox(height: 12),
        RetroDesktopPageDots(
          count: titles.length,
          selectedIndex: page,
          semanticLabel: 'Guide pages',
          onChanged: (next) => setState(() => page = next),
        ),
      ],
    ),
  );
}
```
