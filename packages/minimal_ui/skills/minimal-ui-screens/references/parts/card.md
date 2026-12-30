# Card: `MinimalCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`MinimalListTile`](list-row.md) for many items of the same kind.
- [`MinimalListSection`](grouped-list.md) for settings and other rows that belong together.
- [`MinimalStat`](stat-tile.md) for a single figure.

## How it is made

`MinimalCard(…)`

- `required Widget child`: What it holds.
- `EdgeInsetsGeometry? padding`: The padding inside its border; when null, the style's, or `inset`.
- `VoidCallback? onPressed`: Called when pressed; null for a card that can't be pressed.
- `MinimalCardTreatment? treatment`: How it stands out from the page; `MinimalThemeData.cardTreatment` when null.
- `bool? selected`: Whether it is the chosen one of several, with a border in the text colour; null when it isn't one of several.
- `String? semanticLabel`: What a screen reader reads for a card that can be pressed and has no text.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`MinimalCardTreatment`: `outlined`, `flat`, `raised`, `tinted`, `inset`

Used with it: [`MinimalButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
      child: MinimalCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            MinimalButton(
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
