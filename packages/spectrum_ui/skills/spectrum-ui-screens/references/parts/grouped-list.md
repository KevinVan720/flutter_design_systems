# Grouped list: `SpectrumList`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`SpectrumListTile`](list-row.md) for one long list without groups.
- [`SpectrumCard`](card.md) for content that isn’t a list.
- [`SpectrumSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`SpectrumList(…)`

- `required List<Widget> children`: The rows, usually `SpectrumListTile`s.
- `bool quiet = false`: Whether there is no frame round the rows.
- `String? semanticLabel`: The name of the list, for a screen reader.

Used with it: [`SpectrumListTile`](list-row.md), [`SpectrumSectionHeader`](section-header.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
          const SpectrumSectionHeader(title: Text('Delivery')),
          SpectrumList(
            semanticLabel: 'Delivery',
            children: [
              SpectrumListTile(
                title: const Text('Email'),
                isSelected: channel == 'Email',
                onPressed: () => setState(() => channel = 'Email'),
              ),
              SpectrumListTile(
                title: const Text('Post'),
                isSelected: channel == 'Post',
                onPressed: () => setState(() => channel = 'Post'),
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
