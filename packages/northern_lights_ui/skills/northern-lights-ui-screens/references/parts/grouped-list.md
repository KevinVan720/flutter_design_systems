# Grouped list: `AuroraListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`AuroraListTile`](list-row.md) for one long list without groups.
- [`AuroraCard`](card.md) for content that isn’t a list.
- [`AuroraSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`AuroraListGroup(…)`

- `required List<Widget> children`: The rows, usually `AuroraListTile`s.
- `Widget? header`: The title above the group.
- `Widget? footer`: A note under the group.
- `bool divided = false`: Whether to draw lines between the rows.

Used with it: [`AuroraListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
          AuroraListGroup(
            header: const Text('Delivery'),
            footer: Text('Deliver by $channel'),
            children: [
              AuroraListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              AuroraListTile(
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
