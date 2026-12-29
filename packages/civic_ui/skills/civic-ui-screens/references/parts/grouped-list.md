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

- `required String label`: What was asked, in a few words: Name, Date of birth.
- `required Widget value`: The answer, as the reader gave it.
- `String? actionLabel`: The action's word, in the reader's language: Change.
- `String? actionSemanticLabel`: What a screen reader hears for the action: Change your name.
- `VoidCallback? onActionPressed`: Called by the action; null shows no action.
- `Uri? actionUrl`: The address of the question's page the action goes back to: with one, Change is read as a link to it (`CivicLink.url`); without one, as a button that runs `onActionPressed` in place.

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
