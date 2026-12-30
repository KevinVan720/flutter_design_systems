# Floating action button: `StudioFloatingKey`

A floating action button stays within reach while the page scrolls.

**Use it** for the one thing people most often start on this screen, such as a new note.

**Use instead:**

- [`StudioButton`](button.md) for every other action.
- [`StudioAppBar`](app-bar.md) for an action on the page itself, such as saving it.

## How it is made

`StudioFloatingKey(…)`

- `required Widget icon`: Its icon.
- `required String? tooltip`: What it does, for a screen reader; on a round button it also shows in a `StudioTooltip`.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `FocusNode? focusNode`: The focus node; null creates one.

`StudioFloatingKey.extended(…)`: A button with `icon` and `label`. Also takes `required Widget label`.

## Create a note

Add a note using the floating plus at the lower end of the preview. The count at the top changes each time.

```dart
import 'package:studio_ui/studio_ui.dart';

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
            child: StudioFloatingKey.extended(
              icon: const Icon(LucideIcons.plus),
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
