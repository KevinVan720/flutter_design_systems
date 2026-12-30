# Grouped list: `ClayGroup`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`ClayListTile`](list-row.md) for one long list without groups.
- [`ClayCard`](card.md) for content that isn’t a list.
- [`ClaySectionHeader`](section-header.md) for a name above anything else.

## How it is made

`ClayGroup(…)`

- `required List<Widget> children`: The rows, in order.
- `Widget? header`: The heading above the card.
- `Widget? headerTrailing`: A widget at the end of the `header`, such as a button.
- `Widget? footer`: A text below the card.
- `double? dividerIndent`: The space before the lines between the rows; null begins them at the text of the first row.

Used with it: [`ClayListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:clay_ui/clay_ui.dart';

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
          ClayGroup(
            header: Text('Delivery'),
            children: [
              ClayListTile(
                title: Text('Email'),
                checked: channel == 'Email',
                onTap: () => setState(() => channel = 'Email'),
              ),
              ClayListTile(
                title: Text('Post'),
                checked: channel == 'Post',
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
