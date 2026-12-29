# Board: `GlassBoard`

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [`GlassReorderableSection`](reorderable-list.md) for one list in its own order.
- [`GlassTable`](data-table.md) for records people sort and compare.

## How it is made

`GlassBoard<T>(…)`

- `required List<RawBoardColumn<T>> columns`: The columns with their cards.
- `required String Function(T) labelOf`: A card’s name for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds what stands on a card.
- `ValueChanged<RawBoardMove<T>>? onMove`: Receives a card, where it was and where it goes. Your code moves it.
- `bool Function(RawBoardMove<T>)? canMove`: Whether a card may go to a place.
- `Object Function(T)? keyOf`: Provides a stable identity for a card whose content changes.
- `ValueChanged<T>? onActivate`: Runs when the reader opens a card.
- `double? columnWidth`: A column’s width, where they don’t all fit.
- `EdgeInsets padding = EdgeInsets.zero`: The room round the columns, which scrolls with them.
- `ScrollController? controller`: Scrolls the board sideways.
- `String? semanticLabel`: What a screen reader calls the board.
- `Brightness? brightness`: Light or dark; the platform's when null.

## Move a card

Drag a card within its column or to the next one. The counts change with it. At phone width the board scrolls sideways and stops at each column.

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
    child: GlassBoard<Task>(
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
