# Board: `CyberdeckBoard`

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [`CyberdeckReorderableList`](reorderable-list.md) for one list in its own order.
- [`CyberdeckDataTable`](data-table.md) for records people sort and compare.

## How it is made

`CyberdeckBoard<T>(…)`

- `required List<RawBoardColumn<T>> columns`: The columns with their cards.
- `required String Function(T) labelOf`: The name of a card, for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds what is on a card.
- `ValueChanged<RawBoardMove<T>>? onMove`: Called with the card, the column and the place it was moved to; null: cards can't be moved.
- `bool Function(RawBoardMove<T>)? canMove`: Whether a card may be moved to a place; null allows all.
- `Object Function(T)? keyOf`: What identifies a card; null takes the item itself.
- `ValueChanged<T>? onActivate`: Called when a card is pressed; null: a press does nothing.
- `double columnWidth = 264`: The width of a column where they don't all fit.
- `EdgeInsets padding = EdgeInsets.zero`: The space around the columns.
- `ScrollController? controller`: Scrolls the board sideways.
- `String? semanticLabel`: The name for a screen reader.

## Move a card

Drag a card within its column or to the next one. The counts change with it. At phone width the board scrolls sideways and stops at each column.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

typedef Task = ({String title, String due, int notes});

class MoveCard extends StatefulWidget {
  const MoveCard({super.key});
  @override
  State<MoveCard> createState() => _MoveCardState();
}

class _MoveCardState extends State<MoveCard> {
  final columns = <String, List<Task>>{
    'To do': [
      (title: 'Order the paper', due: 'Dec 27', notes: 5),
      (title: 'Choose a cover', due: 'Jan 4', notes: 2),
    ],
    'Doing': [(title: 'Check the proofs', due: 'Dec 30', notes: 3)],
    'Done': [(title: 'Ask the printer', due: 'Dec 22', notes: 1)],
  };

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.textScalerOf(context).scale(320),
    child: CyberdeckBoard<Task>(
      columns: [
        for (final MapEntry(:key, :value) in columns.entries)
          RawBoardColumn(id: key, label: key, items: value),
      ],
      labelOf: (task) => task.title,
      onMove: (move) => setState(() {
        columns[move.from.column]!.remove(move.item);
        columns[move.to.column]!.insert(move.to.index, move.item);
      }),
      itemBuilder: (context, task) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(task.title),
          Wrap(
            spacing: 16,
            children: [Text(task.due), Text('Notes: ${task.notes}')],
          ),
        ],
      ),
    ),
  );
}
```
