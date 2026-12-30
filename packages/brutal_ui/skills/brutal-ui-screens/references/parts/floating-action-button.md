# Floating action button: `BrutalFloatingButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`BrutalButton`](button.md) for every other action.
- [`BrutalAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`BrutalFloatingButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables the button.
- `required Widget icon`: The icon.
- `required String tooltip`: Its name when it has no `label`, shown in a `BrutalTooltip` and read by a screen reader.
- `Widget? label`: The label beside the icon: a `Text` or any widget.

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
            child: BrutalFloatingButton(
              icon: const Icon(LucideIcons.plus),
              tooltip: 'Add note',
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
