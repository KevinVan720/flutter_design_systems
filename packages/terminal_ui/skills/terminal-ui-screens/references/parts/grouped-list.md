# Grouped list: `TermPane`

A grouped list puts rows that belong together under one name.

**Use it** for settings and other short lists.

**Use instead:**

- [`TermListTile`](list-row.md) for one long list without groups.
- [`TermSectionHeader`](section-header.md) for a name above anything else.

## How it is made

`TermPane(…)`

- `Widget? title`: The main heading or row label.
- `Widget? trailing`: The text cuts into the top line at the end, dim: a count, a branch, a state.
- `Color? trailingColor`: The colour of `trailing` where it is a state to see at a glance (a run `failed` in the danger colour); null: dim.
- `Widget? footer`: Places a short note on the bottom line of the pane.
- `bool? focused`: Whether the line is doubled; null: while focus is inside the pane.
- `bool raised = false`: Whether the pane floats over the screen (a dialog, a menu, a toast): filled with the theme's surface.
- `EdgeInsetsGeometry? padding`: The space between the line and `child`; null: its style's `padding`, else one cell at each side.
- `required Widget child`: What the pane holds.

`TermPane.list(…)`: A frame round `children`, rows that run from line to line inside it: a list's rows, each holding its own one-cell inset. Also takes `required List<Widget> children`. Without `padding`, `child`.

Used with it: [`TermListTile`](list-row.md).

## Choose a delivery channel

Choose Email or Post under Delivery. The line beneath the group shows which channel will be used.

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
          TermPane.list(
            title: Text('Delivery'),
            children: [
              for (final name in ['Email', 'Post'])
                TermListTile(
                  title: Text(name),
                  onTap: () => setState(() => channel = name),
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
