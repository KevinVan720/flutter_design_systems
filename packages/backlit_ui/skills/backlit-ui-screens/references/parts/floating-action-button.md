# Floating action button: `BacklitFloatingActionButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`BacklitButton`](button.md) for every other action.
- [`BacklitAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`BacklitFloatingActionButton(…)`

- `required Widget icon`: The icon on the button.
- `required VoidCallback? onPressed`: Called when it is pressed; null turns it off.
- `Widget? label`: Words beside the icon.
- `String? semanticLabel`: Names the action for a screen reader, when there is no label.
- `FocusNode? focusNode`: Its focus; its own when null.
- `bool autofocus = false`: Whether it takes the focus when the page opens.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Used with it: [`BacklitIcon`](page.md).

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: BacklitFloatingActionButton(
                icon: const BacklitIcon(BacklitIcons.add),
                label: const Text('Add note'),
                onPressed: () => setState(() => notes++),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
```
