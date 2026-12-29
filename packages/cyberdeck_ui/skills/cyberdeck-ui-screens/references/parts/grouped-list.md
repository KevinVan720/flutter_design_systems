# Grouped list: `CyberdeckDataFrame`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`CyberdeckListTile`](list-row.md) for one long list without groups.
- [`CyberdeckCard`](card.md) for content that isn’t a list.
- [`CyberdeckSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`CyberdeckDataFrame(…)`

- `Widget? header`: Optional column header bar (e.g. `CyberdeckListHeader`).
- `required List<Widget> children`: The list rows inside the frame.
- `double? trailingWidth`: Optional fixed width for the trailing column so dividers align across rows.

## Its pieces

`CyberdeckListHeader(…)`

- `Widget? indexLabel`: Label for the start index column (e.g.
- `required Widget titleLabel`: Label for the primary content column.
- `Widget? trailingLabel`: Optional label for the trailing status / value column.

Used with it: [`CyberdeckListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

class ChooseChannel extends StatefulWidget {
  const ChooseChannel({super.key});
  @override
  State<ChooseChannel> createState() => _ChooseChannelState();
}

class _ChooseChannelState extends State<ChooseChannel> {
  String channel = 'Email';
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CyberdeckDataFrame(
            header: const CyberdeckListHeader(titleLabel: Text('Delivery')),
            children: [
              CyberdeckListTile(
                title: const Text('Email'),
                onTap: () => setState(() => channel = 'Email'),
              ),
              CyberdeckListTile(
                title: const Text('Post'),
                showRule: false,
                onTap: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}
```
