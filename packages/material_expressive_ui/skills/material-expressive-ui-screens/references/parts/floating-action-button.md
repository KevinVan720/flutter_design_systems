# Floating action button: `ExpressiveFloatingActionButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`ExpressiveFilledButton`](button.md) for every other action.
- [`ExpressiveAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`ExpressiveFloatingActionButton(…)`

- `required Widget icon`: The icon, such as an `Icon` with one of `ExpressiveSymbols`.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `String? semanticLabel`: The name for a screen reader, such as `New message`.
- `ExpressiveFabSize size = ExpressiveFabSize.standard`: The size.
- `ExpressiveFabColor color = ExpressiveFabColor.primaryContainer`: The colours.
- `bool lowered = false`: Whether its shadow is lower, for a button over something that already floats.
- `String? tooltip`: The text of its tooltip.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveFloatingActionButton.extended(…)`: A floating button with an icon and a `label`. Also takes `required Widget label`, `bool expanded = true`, `Widget? mark`. Without `semanticLabel`.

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
