# Card: `PolariscopeCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`PolariscopeListTile`](list-row.md) for many items of the same kind.
- [`PolariscopeListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`PolariscopeStat`](stat-tile.md) for a single figure.

## How it is made

`PolariscopeCard(…)`

- `required Widget child`: The card's content.
- `EdgeInsetsGeometry? padding`: Space inside the plate.
- `PolariscopeBands? bands`: The colour this plate holds at rest, or null for the theme's.
- `bool focused = false`: Whether the keyboard's focus is on it: the tint slides over the plate as over a key.

Used with it: [`PolariscopeBands`](plastic.md), [`PolariscopeButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      child: PolariscopeCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 8),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            PolariscopeButton(
              onPressed: () => setState(() => pinned = !pinned),
              child: Text(pinned ? 'Unpin' : 'Pin'),
            ),
          ],
        ),
      ),
    ),
  );
}
```
