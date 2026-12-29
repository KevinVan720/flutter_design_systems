# Table: `AntTable`

A table sets the same facts of several items side by side.

**Use it** for comparing a few items, such as the prices of three plans.

**Use instead:**

- [`AntDataTable`](data-table.md) for rows people sort.
- [`AntDescriptions`](description-list.md) for the facts of one item.
- [`AntListItem`](list-row.md) for items with one or two facts.

## How it is made

`AntTable(…)`

- `required List<AntTableColumn> columns`: The columns.
- `required List<List<Widget>> rows`: The rows, each with a cell for every column.
- `AntSize? size`: How much room the cells leave; the most when null, and on a phone the middle one.
- `bool bordered = false`: Whether lines stand between the columns and round it all.
- `String? semanticLabel`: What a screen reader calls it.

## Its pieces

`AntSize`: `small`, `middle`, `large`

`AntTableColumn(…)`

- `required Widget title`: Its name.
- `bool numeric = false`: Whether it holds numbers: they stand at its end, one under another.
- `double? width`: How wide it is; by what is in it when null.

Used with it: [`AntButton`](icon-button.md).

## Compare costs

Compare the two costs. Switch between one and two orders and check how both amounts change.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
          AntTable(
            semanticLabel: 'Costs',
            columns: const [
              AntTableColumn(title: Text('Item')),
              AntTableColumn(title: Text('Cost'), numeric: true),
            ],
            rows: [
              [const Text('Paper'), Text(doubleOrder ? '£8' : '£4')],
              [const Text('Ink'), Text(doubleOrder ? '£14' : '£7')],
            ],
          ),
          const SizedBox(height: 12),
          AntButton(
            onPressed: () => setState(() => doubleOrder = !doubleOrder),
            child: Text(doubleOrder ? 'One order' : 'Two orders'),
          ),
        ],
      ),
    ),
  );
}
```
