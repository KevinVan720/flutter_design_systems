# Animated rows: `WeAnimatedRows`

Animated rows show what changed in a list: a row that comes opens its own room, one that goes gives it back, and the others move over.

**Use them** for a list that changes while people look at it, such as a basket or a to-do list.

**Use instead:**

- [`WeReorderableList`](reorderable-list.md) when people put the rows in order themselves.
- [`WeFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.
- [`WeListTile`](list-row.md) for a list that stays as it is.

## How it is made

`WeAnimatedRows<T>(…)`

- `required List<T> items`: The items, in order.
- `required RawAnimatedRowBuilder<T> itemBuilder`: Builds an item's row.
- `Object? Function(T)? keyOf`: What tells an item from the others, the same from list to list; null: the item itself.
- `double spacing = 0`: The room between two rows.

Used with it: [`WeButton`](button.md), [`WeListGroup`](grouped-list.md), [`WeListTile`](list-row.md).

## Pack a bag

Add an item, sort the bag, then choose a row to take it out. Take one out and add it again before the row has gone: it turns round where it is.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        spacing: 12,
        children: [
          WeListGroup(
            children: [
              WeAnimatedRows(
                items: bag,
                itemBuilder: (context, item) => WeListTile(
                  title: Text(item),
                  trailing: const Text('Take out'),
                  onTap: () => takeOut(item),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              WeButton(
                onPressed: spare.isEmpty ? null : add,
                child: const Text('Add'),
              ),
              WeButton(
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
