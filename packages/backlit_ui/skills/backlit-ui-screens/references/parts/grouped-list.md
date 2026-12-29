# Grouped list: `BacklitListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`BacklitListTile`](list-row.md) for one long list without groups.
- [`BacklitCard`](card.md) for content that isn’t a list.
- [`BacklitSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`BacklitListGroup(…)`

- `required List<Widget> children`: The rows, usually `BacklitListTile`s.
- `Widget? header`: The section's name, over the panel.
- `Widget? footer`: A note under the panel.
- `bool divided = false`: Whether thin lines stand between the rows.

Used with it: [`BacklitListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
          BacklitListGroup(
            header: const Text('Delivery'),
            footer: Text('Deliver by $channel'),
            children: [
              BacklitListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              BacklitListTile(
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
