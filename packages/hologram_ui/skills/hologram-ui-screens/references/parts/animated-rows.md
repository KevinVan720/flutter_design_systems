# Animated rows: `HologramAnimatedRows`

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [`HologramReorderableList`](reorderable-list.md) when people put the rows in order themselves.
- [`HologramFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.
- [`HologramListRow`](list-row.md) for a list that stays as it is.

## How it is made

`HologramAnimatedRows<T>(…)`

- `required List<T> items`: The items, in order.
- `required RawAnimatedRowBuilder<T> itemBuilder`: Builds the row for an item.
- `Object? Function(T)? keyOf`: What identifies an item from one list to the next; null uses the item itself.
- `double spacing = 0`: The distance between two rows.

Used with it: [`HologramButton`](button.md), [`HologramListRow`](list-row.md).

## Pack a bag

Add an item, sort the bag, then choose a row to take it out. Take one out and add it again before the row has gone: it turns round where it is.

```dart
import 'package:hologram_ui/hologram_ui.dart';

class PackBag extends StatefulWidget {
  const PackBag({super.key});
  @override
  State<PackBag> createState() => _PackBagState();
}

class _PackBagState extends State<PackBag> {
  final spare = ['Umbrella', 'Camera', 'Socks'];
  List<String> bag = ['Passport', 'Charger', 'Book'];

  void add() => setState(
    () => bag = [...bag.take(1), spare.removeLast(), ...bag.skip(1)],
  );

  void takeOut(String item) => setState(() {
    spare.add(item);
    bag = [...bag]..remove(item);
  });

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          HologramAnimatedRows(
            items: bag,
            itemBuilder: (context, item) => HologramListRow(
              title: Text(item),
              subtitle: const Text('Take out'),
              onTap: () => takeOut(item),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              HologramButton.primary(
                onPressed: spare.isEmpty ? null : add,
                child: const Text('Add'),
              ),
              HologramButton(
                onPressed: () => setState(() => bag = [...bag]..sort()),
                child: const Text('Sort'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
