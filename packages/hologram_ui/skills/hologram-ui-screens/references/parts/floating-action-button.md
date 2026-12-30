# Floating action button: `HologramFloatingButton`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`HologramButton`](button.md) for every other action.
- [`HologramAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`HologramFloatingButton(…)`

- `required Widget icon`: The icon.
- `required String? semanticLabel`: The name for a screen reader, for a button without a label.
- `required VoidCallback? onPressed`: Called on a tap; null disables the button.
- `FocusNode? focusNode`: The focus node; null creates one.

`HologramFloatingButton.extended(…)`: A button with an `icon` and a `label`. Also takes `required Widget label`. Without `semanticLabel`.

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CreateNote extends StatefulWidget {
  const CreateNote({super.key});

  @override
  State<CreateNote> createState() => _CreateNoteState();
}

class _CreateNoteState extends State<CreateNote> {
  int notes = 0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(notes == 1 ? '1 note' : '$notes notes'),
        ),
      ),
      PositionedDirectional(
        end: 16,
        bottom: 16,
        child: HologramFloatingButton(
          icon: const Icon(LucideIcons.plus),
          semanticLabel: 'Create a note',
          onPressed: () => setState(() => notes++),
        ),
      ),
    ],
  );
}
```
