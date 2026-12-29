# Grouped list: `PixelListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`PixelListTile`](list-row.md) for one long list without groups.
- [`PixelCard`](card.md) for content that isn’t a list.
- [`PixelSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`PixelListGroup(…)`

- `required List<Widget> children`: The rows: usually PixelListTiles.
- `Widget? header`: The group's name, over it.
- `Widget? footer`: A note under the group.

Used with it: [`PixelGapY`](page.md), [`PixelListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
          PixelListGroup(
            header: const Text('Delivery'),
            children: [
              PixelListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              PixelListTile(
                title: const Text('Post'),
                selected: channel == 'Post',
                onTap: () => setState(() => channel = 'Post'),
              ),
            ],
          ),
          const PixelGapY(6),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}
```
