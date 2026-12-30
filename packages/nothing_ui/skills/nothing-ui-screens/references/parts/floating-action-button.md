# Floating action button: `NothingFloatingActionButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`NothingButton`](button.md) for every other action.
- [`NothingAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`NothingFloatingActionButton(…)`

- `required Widget icon`: The icon on the button.
- `required VoidCallback? onPressed`: Called when the button is pressed. Null disables it.
- `Widget? label`: The text beside the icon.
- `String? semanticLabel`: The name of the action for a screen reader, when there is no label.
- `bool accent = false`: Whether the button has the accent colour instead of black, or white on a dark page.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Used with it: [`NothingIcon`](icons-and-pictures.md).

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
            child: NothingFloatingActionButton(
              icon: const NothingIcon(NothingIcons.add),
              label: const Text('Add note'),
              onPressed: () => setState(() => notes++),
            ),
          ),
        ],
      ),
    ),
  );
}
```
