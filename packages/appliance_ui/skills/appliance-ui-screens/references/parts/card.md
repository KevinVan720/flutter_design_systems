# Card: `AppliancePanel`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`ApplianceListTile`](list-row.md) for many items of the same kind.
- [`ApplianceListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`ApplianceStat`](stat-tile.md) for a single figure.

## How it is made

`AppliancePanel(…)`

- `required Widget child`: The content.
- `EdgeInsetsGeometry? padding`: The space round `child`; null uses 16 on all sides.
- `VoidCallback? onTap`: Called when the panel is pressed; null for a panel that can't be pressed.
- `String? semanticLabel`: The name for a screen reader, when the panel can be pressed.
- `bool clip = false`: Whether `child` is cut off at the round corners, as for a picture.

Used with it: [`ApplianceButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      child: AppliancePanel(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            ApplianceButton(
              child: Text(pinned ? 'Unpin' : 'Pin'),
              onPressed: () => setState(() => pinned = !pinned),
            ),
          ],
        ),
      ),
    ),
  );
}
```
