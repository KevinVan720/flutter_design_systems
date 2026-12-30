# Grouped list: `HyperListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`HyperListTile`](list-row.md) for one long list without groups.
- [`HyperCard`](card.md) for content that isn’t a list.
- [`HyperSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`HyperListGroup(…)`

- `required List<Widget> children`: The rows.
- `Widget? header`: The title above the rows.
- `Widget? footer`: The note below the rows.
- `bool divided = false`: Whether there are lines between the rows, for rows of different heights.

Used with it: [`HyperListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
          HyperListGroup(
            header: const Text('Delivery'),
            footer: Text('Deliver by $channel'),
            children: [
              HyperListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              HyperListTile(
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
