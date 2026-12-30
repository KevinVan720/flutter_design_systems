# App bar: `HyperSliverAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`HyperToolbar`](toolbar.md) for the tools that work on the content.
- [`HyperMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`HyperSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`HyperSliverAppBar(…)`

- `required Widget title`: The title of the page. It stands large at the top, and gets small in the bar as the page goes up.
- `Widget? largeTitle`: What stands large in place of the title, such as a greeting.
- `Widget? subtitle`: A line under the large title.
- `Widget? searchField`: A `HyperSearchField` under the large title. It folds away first as the page goes up.
- `Widget? leading`: A button before the title. When null, a Back button shows if there is a page to go back to.
- `List<Widget> actions = const []`: Buttons at the end of the bar.
- `bool automaticallyImplyLeading = true`: Whether to show a Back button when there is a page to go back to.
- `bool centerTitle = true`: As `HyperAppBar.centerTitle`.
- `bool? isLarge`: Whether the title is large at first. When null, it is on a phone and not in a wide window.
- `double maxWidth = hyperPageWidth`: The largest width of the page's content, as in `HyperAppBar.maxWidth`.

## Its pieces

`HyperSliverListGroup(…)`

- `required int itemCount`: How many rows there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the row at an index.
- `ChildIndexGetter? findChildIndexCallback`: The index of the row with a key, so that it keeps its state when the rows change places: the key of what `itemBuilder` builds.

Used with it: [`HyperButton`](button.md), [`HyperListTile`](list-row.md), [`HyperSearchField`](search-field.md), [`HyperSliverPage`](page.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      HyperSliverAppBar(
        title: const Text('Notes'),
        subtitle: Text(saved ? 'Saved' : 'Unsaved'),
        isLarge: true,
        searchField: const HyperSearchField(hintText: 'Search notes'),
        actions: [
          HyperButton(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      HyperSliverPage(
        sliver: HyperSliverListGroup(
          itemCount: 8,
          itemBuilder: (context, i) =>
              HyperListTile(title: Text('Note ${i + 1}')),
        ),
      ),
    ],
  );
}
```
