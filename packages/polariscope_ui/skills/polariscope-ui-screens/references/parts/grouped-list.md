# Grouped list: `PolariscopeListGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`PolariscopeListTile`](list-row.md) for one long list without groups.
- [`PolariscopeCard`](card.md) for content that isn’t a list.
- [`PolariscopeSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`PolariscopeListGroup(…)`

- `required List<Widget> children`: The rows, usually `PolariscopeListTile`s.
- `String? header`: The section's name, above the plate.
- `String? footer`: A note under the plate.
- `double dividerIndent = 16`: How far in from the start the hairlines between rows begin.

Used with it: [`PolariscopeListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
          PolariscopeListGroup(
            header: 'Delivery',
            children: [
              PolariscopeListTile(
                title: const Text('Email'),
                selected: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              PolariscopeListTile(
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
