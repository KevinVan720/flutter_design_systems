# Card: `HyperCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`HyperListTile`](list-row.md) for many items of the same kind.
- [`HyperListGroup`](grouped-list.md) for settings and other rows that belong together.
- [`HyperStat`](stat-tile.md) for a single figure.

## How it is made

`HyperCard(…)`

- `required Widget child`: The content of the card.
- `VoidCallback? onTap`: Called when the card is tapped. Without it the card is not a button.
- `String? semanticLabel`: What a screen reader says in place of what is on it.
- `FocusNode? focusNode`: Its focus when it is pressed; its own when null.
- `WidgetStatesController? statesController`: Its states when it is pressed, to read or to set.

Used with it: [`HyperBackdrop`](page.md), [`HyperButton`](button.md), [`HyperScene`](page.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class PinNote extends StatefulWidget {
  const PinNote({super.key});
  @override
  State<PinNote> createState() => _PinNoteState();
}

class _PinNoteState extends State<PinNote> {
  bool pinned = false;
  int opened = 0;

  @override
  Widget build(BuildContext context) => HyperScene(
    backdrop: evening,
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HyperCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Route note'),
                    const SizedBox(height: 8),
                    const Text('Meet at the west entrance.'),
                    const SizedBox(height: 12),
                    HyperButton(
                      onPressed: () => setState(() => pinned = !pinned),
                      child: Text(pinned ? 'Unpin' : 'Pin'),
                    ),
                  ],
                ),
              ),
              // It sinks under a finger, and tilts towards it.
              HyperCard(
                onTap: () => setState(() => opened++),
                child: Text('Map · opened $opened times'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
```
