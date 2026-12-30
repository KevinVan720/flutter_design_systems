# Grouped list: `StreamlineListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`StreamlineListTile`](list-row.md) for one long list without groups.
- [`StreamlineCard`](card.md) for content that isn’t a list.
- [`StreamlineSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`StreamlineListGroup(…)`

- `required List<Widget> children`: The rows, usually `StreamlineListTile`s.
- `Widget? header`: What stands above the card, usually a `StreamlineSectionHeader`.
- `Widget? footer`: A note below the card.

Used with it: [`StreamlineListTile`](list-row.md), [`StreamlineSectionHeader`](section-header.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
          StreamlineListGroup(
            header: const StreamlineSectionHeader(title: 'Delivery'),
            children: [
              StreamlineListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              StreamlineListTile(
                title: const Text('Post'),
                selected: channel == 'Post',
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
