# Board: `AntBoard`

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [`AntReorderableList`](reorderable-list.md) for one list in its own order.
- [`AntDataTable`](data-table.md) for records people sort and compare.

## How it is made

`AntBoard<T>(…)`

- `required List<RawBoardColumn<T>> columns`: The columns, from the start of the reading direction.
- `required String Function(T) labelOf`: A card's name, for a screen reader's messages.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds what is on a card.
- `ValueChanged<RawBoardMove<T>>? onMove`: Called with the move a person made; null: the cards stay where they are.
- `bool Function(RawBoardMove<T>)? canMove`: Whether a card may go to a place; null: anywhere. No place opens where it is false.
- `Object Function(T)? keyOf`: A card's key, unique on the board; null: the card itself.
- `ValueChanged<T>? onActivate`: Called when a card is pressed, or Enter pressed on it; null: a press does nothing.
- `double columnWidth = 256`: A column's width where the columns don't all fit; where they do they share the board's width.
- `EdgeInsets padding = EdgeInsets.zero`: The space around the columns, which scrolls with them.
- `ScrollController? controller`: The controller for scrolling sideways; null creates one.
- `String? semanticLabel`: The name for a screen reader.

## Move a card

Drag a card within its column or to the next one. The counts change with it. At phone width the board scrolls sideways and stops at each column.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
    child: AntBoard<Task>(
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
