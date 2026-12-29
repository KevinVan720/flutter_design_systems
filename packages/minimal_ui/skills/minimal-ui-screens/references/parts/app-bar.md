# App bar: `MinimalAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`MinimalToolbar`](toolbar.md) for the tools that work on the content.
- [`MinimalMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`MinimalSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`MinimalAppBar(…)`

- `String? title`: Identifies the current screen.
- `String? subtitle`: One secondary line: the root's mono meta (a date, a count), a pushed page's id beside its title, or the sheet's context pill.
- `String? parent`: Where a pushed page was reached from (`Habits`), printed as the breadcrumb before the title in the compact register.
- `Widget? leading`: What stands before the title: a back button.
- `List<Widget> actions = const <Widget>[]`: Widgets at the action end of the bar.
- `bool? large`: The root register (leading title plus meta) pinned on or off; null derives it from the route.
- `Widget? titleTrailing`: A control beside the root title (a range or scope menu), before the meta; ignored by the compact and sheet registers.

Used with it: [`MinimalButton`](button.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      MinimalAppBar(
        title: 'Notes',
        actions: [
          MinimalButton(
            child: Text('Save'),
            onPressed: () => setState(() => saved = true),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
