# Floating action button: `ExpressiveFloatingActionButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`ExpressiveFilledButton`](button.md) for every other action.
- [`ExpressiveAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`ExpressiveFloatingActionButton(…)`

- `required Widget icon`: Symbol on the floating action.
- `required VoidCallback? onPressed`: Creates a note and updates the count.
- `String? semanticLabel`: What a screen reader says: the action (`New message`).
- `ExpressiveFabSize size = ExpressiveFabSize.standard`: The size: 56, 80 or 96dp.
- `ExpressiveFabColor color = ExpressiveFabColor.primaryContainer`: The colour style.
- `bool lowered = false`: Whether the FAB sits low (`loweredElevation`: level 1 rather than 3), for a FAB over a surface that already floats.
- `String? tooltip`: A tooltip message, announced as the FAB's hint.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveFloatingActionButton.extended(…)`: An extended FAB (Flutter's `FloatingActionButton.extended`): the icon and a label on a pill 56, 80 or 96dp tall (Compose's `Small`/`Medium`/`LargeExtendedFloatingActionButton` with `expanded`). Also takes `required Widget label`, `bool expanded = true`, `Widget? mark`. Without `semanticLabel`.

## Its pieces

`ExpressiveFabColor`: `primaryContainer`, `secondaryContainer`, `tertiaryContainer`, `primary`, `secondary`, `tertiary`

`ExpressiveFabSize`: `standard`, `medium`, `large`

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});

  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  int notes = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 420),
    child: SizedBox(
      height: 184,
      child: Stack(
        children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: Text('Notes: $notes'),
          ),
          Align(
            alignment: AlignmentDirectional.bottomEnd,
            child: ExpressiveFloatingActionButton.extended(
              icon: Icon(ExpressiveSymbols.add),
              label: Text('Add note'),
              onPressed: () => setState(() => notes++),
            ),
          ),
        ],
      ),
    ),
  );
}
```
