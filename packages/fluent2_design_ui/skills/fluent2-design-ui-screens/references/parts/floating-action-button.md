# Floating action button: `Fluent2FloatingActionButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`Fluent2Button`](button.md) for every other action.
- [`Fluent2AppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`Fluent2FloatingActionButton(…)`

- `required Widget icon`: Symbol on the floating action.
- `required VoidCallback? onPressed`: Creates a note and updates the count.
- `Widget? label`: Text beside the plus.
- `String? semanticLabel`: The name for a screen reader; when null `label`, or else "Create" in the app's language.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
            child: Fluent2FloatingActionButton(
              icon: Icon(Fluent2Icons.add),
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
