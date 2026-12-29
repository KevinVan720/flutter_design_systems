# Grouped list: `OneListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`OneListTile`](list-row.md) for one long list without groups.
- [`OneCard`](card.md) for content that isn’t a list.
- [`OneSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`OneListGroup(…)`

- `required List<Widget> children`: The rows, usually `OneListTile`s.
- `Widget? header`: The title above the group.
- `Widget? footer`: A note under the group.
- `bool framed = true`: Whether it brings its card; without one the rows stand on the page, as in the list beside an open page.

Used with it: [`OneListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
          OneListGroup(
            header: const Text('Delivery'),
            footer: Text('Deliver by $channel'),
            children: [
              OneListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              OneListTile(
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
