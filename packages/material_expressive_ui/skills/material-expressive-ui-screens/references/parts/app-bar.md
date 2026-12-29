# App bar: `ExpressiveAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`ExpressiveFloatingToolbar`](toolbar.md) for the tools that work on the content.
- [`ExpressiveMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ExpressiveSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`ExpressiveAppBar(…)`

- `Widget? title`: Identifies the current screen.
- `Widget? subtitle`: One secondary line under the title.
- `Widget? leading`: The navigation icon; the route's exit (`autoLeading`) when null.
- `List<Widget> actions = const <Widget>[]`: Widgets at the action end of the bar.
- `List<ExpressiveMenuEntry> overflow = const <ExpressiveMenuEntry>[]`: Entries the overflow menu ends with.
- `bool large = false`
- `ExpressiveAppBarSize? size`: Small, medium flexible or large flexible.
- `bool centered = false`: Whether the title and subtitle are centred.
- `bool collapsing = false`: Whether a flexible bar collapses as its screen's content scrolls.
- `ExpressiveAppBarScroll? scroll`: Where the bar stands against its content; the scope's (`ExpressiveAppBarScrollScope`) when null, else at rest.

`ExpressiveAppBar.search(…)`: The search app bar (Compose's `AppBarWithSearch`): `search` between the navigation icon and the actions. Also takes `required ExpressiveSearchBar search`. Without `title`, `subtitle`, `large`, `size`, `centered`, `collapsing`.

## Its pieces

`ExpressiveAppBarScroll(…)`

- `double heightOffset = 0`: How far the bar has collapsed, in dp: 0 expanded, negative collapsing.
- `double contentOffset = 0`: How far content has scrolled under the bar, in dp: 0 at rest, negative scrolled.
- `bool overlay = false`: Whether the bar stands over a full-bleed body (a hero under the status bar): transparent at rest, it fills once content passes under it.

`ExpressiveAppBarSize`: `small`, `medium`, `large`

`ExpressiveSearchBar(…)`

- `TextEditingController? controller`: The query's text; one is made when null.
- `String? hintText`: What the empty field says (the strings' `search` when null).
- `Widget? leading`: The leading icon; the search glyph when null.
- `List<Widget> trailing = const <Widget>[]`: Trailing icon buttons (a microphone, a filter).
- `Widget? avatar`: The account avatar at the end (a 30dp circle).
- `VoidCallback? onAvatarTap`: What a tap on the avatar does.
- `String? avatarLabel`: What the avatar is called to assistive technology.
- `List<Widget> filters = const <Widget>[]`: Filter chips under the view's field.
- `ExpressiveSearchResultsBuilder? results`: The view's content for the live query.
- `bool contained = false`: Whether the view keeps the field's pill on a `surfaceContainerLow` page (contained), rather than growing the bar into a full-screen `surfaceContainerHigh` field over a divider.
- `ValueChanged<String>? onChanged`: Told as the query changes.
- `ValueChanged<String>? onSubmitted`: Told when the keyboard's search action submits the query.
- `VoidCallback? onOpen`: Told when the view opens.
- `VoidCallback? onClose`: Told when the view has closed.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveAppBar(
        title: Text('Notes'),
        actions: [
          ExpressiveOutlinedButton(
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
