# List row: `HyperListTile`

A list row shows one item of a list: its name, and a second line where needed.

**Use it** for items of the same kind, one below the other, such as messages.

**Use instead:**

- [`HyperCard`](card.md) for an item with more content and actions of its own.
- [`HyperListGroup`](grouped-list.md) for rows that belong under one name.
- [`HyperTable`](table.md) for comparing several facts of each item.

## How it is made

`HyperListTile(…)`

- `required Widget title`: The first line of the row.
- `Widget? subtitle`: A second line in a softer grey.
- `Widget? leading`: An icon or avatar before the text.
- `Widget? trailing`: A value, icon or control at the end of the row.
- `VoidCallback? onTap`: Called when the row is tapped. Without it the row is not a button.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool showChevron = false`: Whether an arrow at the end says that the row opens a page.
- `bool selected = false`: Whether this is the chosen row.
- `bool enabled = true`: Whether the row can be used.
- `String? semanticLabel`: What a screen reader says in place of its words.
- `FocusNode? focusNode`: Its focus when it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states when it is pressed, to read or to set.

`HyperListTile.choice(…)`: A row that opens a choice, with what is chosen, `value`, and a double arrow at its end. Also takes `Widget? value`. Without `trailing`, `onLongPress`, `showChevron`, `selected`.

`HyperListTile.link(…)`: A row that does something at once, its words in the accent. Without `onLongPress`, `showChevron`, `selected`.

`HyperListTile.hint(…)`: A line that says something about the page under it, on a grey piece of its own and in smaller words: "Finish setting up". Without `subtitle`, `onLongPress`, `selected`, `enabled`.

Used with it: [`HyperListGroup`](grouped-list.md), [`HyperMenu`](menu.md).

## Read a message

Activate the message row to mark it read. Activate it again to return it to Unread.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class ReadMessage extends StatefulWidget {
  const ReadMessage({super.key});
  @override
  State<ReadMessage> createState() => _ReadMessageState();
}

class _ReadMessageState extends State<ReadMessage> {
  bool read = false;
  String folder = 'Inbox';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: HyperListGroup(
        children: [
          HyperListTile(
            title: const Text('Route change'),
            subtitle: Text(read ? 'Read' : 'Unread'),
            onTap: () => setState(() => read = !read),
          ),
          // The choice opens over the row.
          HyperMenu(
            semanticLabel: 'Folder',
            entries: [
              for (final name in ['Inbox', 'Archive'])
                HyperMenuEntry(
                  label: name,
                  checked: name == folder,
                  onPressed: () => setState(() => folder = name),
                ),
            ],
            builder: (_, anchor) => HyperListTile.choice(
              title: const Text('Folder'),
              value: Text(folder),
              onTap: anchor.toggle,
            ),
          ),
        ],
      ),
    ),
  );
}
```
