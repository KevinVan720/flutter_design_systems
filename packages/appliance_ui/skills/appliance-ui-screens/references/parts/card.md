# Card: `AppliancePanel`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`ApplianceListTile`](list-row.md) for many items of the same kind.
- [`ApplianceListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`ApplianceStat`](stat-tile.md) for a single figure.

## How it is made

`AppliancePanel(…)`

- `required Widget child`: What it holds.
- `EdgeInsetsGeometry? padding`: Sets the space between the frame and its content.
- `VoidCallback? onTap`: Runs when the reader activates the component. Leave it unset for a read-only item.
- `String? semanticLabel`: What a screen reader calls a pressable plate.
- `bool clip = false`: Whether child is clipped to the plate's corners.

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
