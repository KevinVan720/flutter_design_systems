# Table: `KeycapTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`KeycapDataTable`](data-table.md) for rows people sort.
- [`KeycapDescriptionList`](description-list.md) for the facts of one item.
- [`KeycapListTile`](list-row.md) for items with one or two facts.

## How it is made

`KeycapTable(…)`

- `required List<KeycapTableColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows, a string per column.

## Its pieces

`KeycapTableColumn(label, …)`

- `Widget label`: Its heading: a `Text` is printed in capitals; any other widget is laid out as given.
- `bool numeric = false`: Whether it holds figures.
- `int flex = 1`: Its share of the width.

Used with it: [`KeycapButton`](button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          KeycapTable(
            columns: const [
              KeycapTableColumn(Text('Item')),
              KeycapTableColumn(Text('Cost'), numeric: true),
            ],
            rows: [
              [Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          KeycapButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
