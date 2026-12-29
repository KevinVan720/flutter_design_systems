# Grouped list: `NothingListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`NothingListTile`](list-row.md) for one long list without groups.
- [`NothingCard`](card.md) for content that isn’t a list.
- [`NothingSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`NothingListGroup(…)`

- `required List<Widget> children`: The rows, usually `NothingListTile`s.
- `Widget? header`: The title above the group.
- `Widget? footer`: A note under the group.

Used with it: [`NothingListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
          NothingListGroup(
            header: const Text('Delivery'),
            footer: Text('Deliver by $channel'),
            children: [
              NothingListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              NothingListTile(
                title: const Text('Post'),
                selected: channel == 'Post',
                onTap: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
```
