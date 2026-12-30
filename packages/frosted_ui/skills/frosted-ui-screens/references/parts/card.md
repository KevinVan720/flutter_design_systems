# Card: `FrostedCard`

A card holds one subject and its actions, apart from the rest of the page.

**Use it** for a subject that makes sense by itself, such as a note.

**Use instead:**

- [`FrostedListTile`](list-row.md) for many items of the same kind.
- [`FrostedListSection`](grouped-list.md) for settings and other rows that belong together.
- [`FrostedStat`](stat-tile.md) for a single figure.

## How it is made

`FrostedCard(…)`

- `required Widget child`: The content.
- `EdgeInsetsGeometry? padding`: The padding; null uses the default.
- `VoidCallback? onPressed`: Called when it is pressed; null for a card without an action.
- `String? semanticLabel`: Its name for a screen reader.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

`FrostedCard.rim(…)`: A card with a line in several colours at the top.

`FrostedCard.record(…)`: A card with that line and a pale `hue` from the top corner, for the top of a page. Also takes `FrostedHue? hue`.

`FrostedCard.hero(…)`: A card with that line and a pale `hue` from the top, with its content in the middle. Also takes `FrostedHue? hue`.

`FrostedCard.ghost(…)`: A very pale card for something that doesn't exist yet.

## Its pieces

`FrostedHue(…)`

- `required Color a`: The first colour of the gradient.
- `required Color b`: The second colour of the gradient.
- `required Color foreground`: The colour of text on `tint`.
- `required Color foregroundDeep`: The colour of text on the gradient itself.
- `required Color tint`: The pale background.
- `required Color tintSolid`: A stronger background, for an avatar or the dot of a legend.
- `required Color edge`: The thin line round a surface in this hue.
- `Color? foregroundQuiet`: The colour of secondary text on `tint`; null uses `foreground` at 72%.
- `Color? foregroundNote`: The colour of a note on `tint`; null uses `foreground` at 80%.

`FrostedHue.turned(…)`: A pastel hue at `degrees` on the colour wheel, for a palette that names no hues of its own. Also takes `double degrees`, `double saturation`, `required bool dark`. Without `a`, `b`, `foreground`, `foregroundDeep`, `tint`, `tintSolid`, `edge`, `foregroundQuiet`, `foregroundNote`.

Used with it: [`FrostedButton`](button.md).

## Pin a note

Pin the route note. Its action changes to Unpin so you can remove the pin again.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      child: FrostedCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Route note'),
            const SizedBox(height: 12),
            const Text('Meet at the west entrance.'),
            const SizedBox(height: 12),
            FrostedButton(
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
