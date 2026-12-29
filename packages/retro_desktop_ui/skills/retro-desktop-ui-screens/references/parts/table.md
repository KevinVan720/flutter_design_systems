# Table: `RetroDesktopTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`RetroDesktopDataTable`](data-table.md) for rows people sort.
- [`RetroDesktopDescriptionList`](description-list.md) for the facts of one item.
- [`RetroDesktopListTile`](list-row.md) for items with one or two facts.

## How it is made

`RetroDesktopTable(…)`

- `required List<RetroDesktopTableColumn> columns`: The columns displayed in order.
- `required List<List<String>> rows`: The rows displayed in order.
- `Widget Function(BuildContext, int, int)? cellBuilder`: A body cell as a widget, by its row and column in `rows`, drawn in the cell in its text's place (a `Text` in the column's type, one line); the text in `rows` stay what the table's widths and a screen reader read.
- `List<String>? total`: The total value displayed after the items.
- `(String, String)? due`: Shows the formatted amount due below a double rule.

## Its pieces

`RetroDesktopTableColumn(label, …)`

- `String label`: The visible or accessible name of this part.
- `double? width`: The width in logical pixels.
- `double flex = 1`: The relative share of remaining layout space.
- `bool figures = false`: Whether its cells are figures, in the fixed-width surface.
- `bool sorted = false`: Whether this column identifies the active sort order.
- `bool end = false`: Whether its cells stand at the column's end, where amounts line up.

Used with it: [`RetroDesktopButton`](button.md), [`RetroDesktopSurface`](page.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class CompareCosts extends StatefulWidget {
  const CompareCosts({super.key});
  @override
  State<CompareCosts> createState() => _CompareCostsState();
}

class _CompareCostsState extends State<CompareCosts> {
  bool doubleOrder = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 760),
    child: RetroDesktopSurface(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RetroDesktopTable(
              columns: const [
                RetroDesktopTableColumn('Item'),
                RetroDesktopTableColumn('Cost', figures: true, end: true),
              ],
              rows: [
                ['Paper', doubleOrder ? '£8' : '£4'],
                ['Ink', doubleOrder ? '£14' : '£7'],
              ],
            ),
            const SizedBox(height: 12),
            RetroDesktopButton(
              Text(doubleOrder ? 'One order' : 'Two orders'),
              onPressed: () => setState(() => doubleOrder = !doubleOrder),
            ),
          ],
        ),
      ),
    ),
  );
}
```
