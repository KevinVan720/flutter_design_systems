# Grouped list: `CivicSummaryCard`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`CivicListRow`](list-row.md) for one long list without groups.
- [`CivicSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`CivicSummaryCard(…)`

- `required Widget title`: The title.
- `required Widget child`: Supplies the content inside the component.
- `List<Widget> actions = const []`: Links at the title's end.

## Its pieces

`CivicSummaryRow(…)`

- `required String label`: The label, such as "Date of birth".
- `required Widget value`: The value.
- `String? actionLabel`: The label of the link, such as "Change".
- `String? actionSemanticLabel`: The name of the link for a screen reader, such as "Change your name"; `actionLabel` and `label` when null.
- `VoidCallback? onActionPressed`: Called when the link is pressed.
- `Uri? actionUrl`: The address of the page to change it, for the browser and a screen reader.

Used with it: [`CivicSummaryList`](description-list.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:civic_ui/civic_ui.dart';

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
          CivicSummaryCard(
            title: Text('Delivery'),
            child: CivicSummaryList(
              rows: [
                for (final name in ['Email', 'Post'])
                  CivicSummaryRow(
                    label: name,
                    value: Text(channel == name ? 'Selected' : 'Available'),
                    actionLabel: 'Choose',
                    actionSemanticLabel: 'Choose $name',
                    onActionPressed: () => setState(() => channel = name),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text('Deliver by $channel'),
        ],
      ),
    ),
  );
}
```
