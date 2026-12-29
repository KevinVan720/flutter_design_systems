# Card: `LedgerSlip`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`LedgerRow`](list-row.md) for many items of the same kind.
- [`LedgerSection`](grouped-list.md) for settings and other rows that belong together.
- [`LedgerStat`](stat-tile.md) for a single figure.

## How it is made

`LedgerSlip(…)`

- `required Widget child`: What is printed on the slip.
- `EdgeInsetsGeometry? padding`: Sets the space between the frame and its content.

Used with it: [`LedgerButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: LedgerSlip(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Route note'),
              const SizedBox(height: 12),
              const Text('Meet at the west entrance.'),
              const SizedBox(height: 12),
              LedgerButton(
                Text(pinned ? 'Unpin' : 'Pin'),
                onPressed: () => setState(() => pinned = !pinned),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
```
