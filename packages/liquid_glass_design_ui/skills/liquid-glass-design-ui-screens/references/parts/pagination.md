# Pagination: `GlassPagination`

Pagination divides a long list into numbered pages.

**Use it** for results people go through in order, or come back to.

**Use instead:**

- [`GlassPageDots`](page-dots.md) for a few pages people swipe through.

## How it is made

`GlassPagination(…)`

- `required int index`: The page shown, from 0.
- `required int count`: How many pages there are.
- `required ValueChanged<int>? onChanged`: Called with the page a key or a chevron goes to; off when null.
- `RawPageWindow window = const RawPageWindow()`: Which pages show around the one shown, and where "…" folds the rest.
- `Brightness? brightness`: Light or dark; null follows the platform.
- `String? semanticLabel`: What a screen reader calls the row.

## Browse result pages

Move between three pages of notes. Each page contains a different title, shown with its page number.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        GlassPagination(
          count: titles.length,
          index: page,
          onChanged: (next) => setState(() => page = next),
        ),
        const SizedBox(height: 12),
        Text('Page ${page + 1} · ${titles[page]}'),
      ],
    ),
  );
}
```
