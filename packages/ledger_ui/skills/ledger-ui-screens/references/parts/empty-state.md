# Empty state: `LedgerEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`LedgerErrorState`](status-view.md) when something went wrong.
- [`LedgerSkeleton`](skeleton.md) while the content is loading.

## How it is made

`LedgerEmptyState(…)`

- `required Widget title`: What is not there, in the serif.
- `Widget? titleItalic`: Text set in the italic after the title, a space between.
- `Widget? body`: More of it, in the second colour.
- `LedgerSeal? seal`: The stamp at the page's top end.
- `Widget? actionLabel`: Sets the text of the empty state’s action.
- `Widget? actionIcon`: The action's icon.
- `VoidCallback? onActionPressed`: Called when the action is pressed.
- `Key? actionKey`: The key set on the action.

## Its pieces

`LedgerSeal(…)`

- `required Widget kicker`: The top line, in tracked capitals.
- `required Widget value`: The middle line, in the italic serif; may break once.
- `required Widget foot`: The bottom line, in the mono.
- `LedgerSealTone tone = LedgerSealTone.success`: Its text colour.
- `LedgerSealSize size = LedgerSealSize.regular`: How large it is pressed.
- `LedgerStamp? stamp`: The stamp it is pressed with; null takes the theme's (`LedgerMarks.stamp`: round, crisp, in the tone's colour and turn).

Used with it: [`LedgerButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                LedgerButton(
                  Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : LedgerEmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              actionLabel: Text('Add book'),
              onActionPressed: () => setState(() => added = true),
            ),
    ),
  );
}
```
