# Grouped list: `WeListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`WeListTile`](list-row.md) for one long list without groups.
- [`WeCard`](card.md) for content that isn’t a list.
- [`WeSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`WeListGroup(…)`

- `required List<Widget> children`: The rows, from the top.
- `Widget? header`: The group's name, over the rows.
- `Widget? footer`: A note under the rows.
- `bool? inset`: Whether it is a block with round corners rather than white from edge to edge; when null, by the window's width.

Used with it: [`WeListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
          WeListGroup(
            header: const Text('Delivery'),
            footer: Text('Deliver by $channel'),
            children: [
              WeListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              WeListTile(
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
