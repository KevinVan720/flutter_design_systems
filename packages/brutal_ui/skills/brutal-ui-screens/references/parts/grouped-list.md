# Grouped list: `BrutalListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`BrutalListTile`](list-row.md) for one long list without groups.
- [`BrutalBlock`](card.md) for content that isn’t a list.
- [`BrutalSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`BrutalListGroup(…)`

- `required List<Widget> children`: The rows, usually BrutalListTiles.
- `Widget? header`: A caption over the frame, as BrutalSectionHeader draws it.
- `Widget? footer`: Help under the frame.

Used with it: [`BrutalListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:brutal_ui/brutal_ui.dart';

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
          BrutalListGroup(
            header: Text('Delivery'),
            children: [
              BrutalListTile(
                title: Text('Email'),
                onTap: () => setState(() => channel = 'Email'),
              ),
              BrutalListTile(
                title: Text('Post'),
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
