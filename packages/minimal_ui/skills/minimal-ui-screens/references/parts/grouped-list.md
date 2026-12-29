# Grouped list: `MinimalListSection`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`MinimalListTile`](list-row.md) for one long list without groups.
- [`MinimalCard`](card.md) for content that isn’t a list.
- [`MinimalSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`MinimalListSection(…)`

- `required List<Widget> children`: Its rows.
- `MinimalDividers? dividers`: Hairlines between the rows.
- `bool gutter = true`: Applies the list’s horizontal gutter.
- `bool inset = false`: Put the group in its own card rather than full bleed on the page.

## Its pieces

`MinimalDividers.rules(…)`

- `EdgeInsetsGeometry indent = EdgeInsets.zero`: How far the rules stand in from the rows' sides, when `ruled`.

`MinimalDividers.none(…)`: No line: the rows stand `gap` apart, their rhythm dividing them. Also takes `double gap = 0`. Without `indent`.

Used with it: [`MinimalListTile`](list-row.md), [`MinimalSectionHeader`](section-header.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const MinimalSectionHeader('Delivery'),
              const SizedBox(height: 12),
              MinimalListSection(
                inset: true,
                children: [
                  MinimalListTile(
                    title: Text('Email'),
                    onTap: () => setState(() => channel = 'Email'),
                  ),
                  MinimalListTile(
                    title: Text('Post'),
                    onTap: () => setState(() => channel = 'Post'),
                  ),
                ],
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
