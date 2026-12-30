# Board: `PixelBoard`

A board shows cards in columns, and people drag a card to another place or another column.

**Use it** for work that goes through a few steps, such as tasks that are waiting, started or finished.

**Use instead:**

- [`PixelReorderableList`](reorderable-list.md) for one list in its own order.
- [`PixelDataTable`](data-table.md) for records people sort and compare.

## How it is made

`PixelBoard<T>(…)`

- `required List<RawBoardColumn<T>> columns`: The columns with their cards.
- `required String Function(T) labelOf`: A card’s name for a screen reader.
- `required Widget Function(BuildContext, T) itemBuilder`: Builds what stands on a card.
- `ValueChanged<RawBoardMove<T>>? onMove`: Receives a card, where it was and where it goes. Your code moves it.
- `bool Function(RawBoardMove<T>)? canMove`: Whether a card may go to a place.
- `Object Function(T)? keyOf`: Provides a stable identity for a card whose content changes.
- `ValueChanged<T>? onActivate`: Runs when the reader opens a card.
- `double columnWidth = 252`: A column’s width.
- `EdgeInsets padding = EdgeInsets.zero`: The space around the columns, which scrolls with them.
- `ScrollController? controller`: The controller for scrolling sideways; null creates one.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`PixelText`](drawn-in-pixels.md).

## Move a card

Drag a card within its column or to the next one. The counts change with it. At phone width the board scrolls sideways and stops at each column.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
    height: 320 * PixelTheme.textScaleOf(context),
    child: PixelBoard<Task>(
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
          PixelText(task.title),
          Wrap(
            spacing: 16,
            children: [PixelText(task.due), PixelText('Notes: ${task.notes}')],
          ),
        ],
      ),
    ),
  );
}
```
