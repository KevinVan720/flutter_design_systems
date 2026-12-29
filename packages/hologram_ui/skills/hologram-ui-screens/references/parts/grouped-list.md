# Grouped list: `HologramListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`HologramListRow`](list-row.md) for one long list without groups.
- [`HologramCard`](card.md) for content that isn’t a list.
- [`HologramSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`HologramListGroup(…)`

- `required List<Widget> children`: The rows; rules run between them.
- `Widget? header`: Words over the group.
- `Widget? footer`: A note under it.

Used with it: [`HologramListRow`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HologramListGroup(
            header: const Text('Delivery'),
            children: [
              for (final option in const ['Email', 'Post'])
                HologramListRow(
                  title: Text(option),
                  selected: channel == option,
                  onTap: () => setState(() => channel = option),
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
