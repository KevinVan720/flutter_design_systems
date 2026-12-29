# Empty state: `ComicEmptyState`

An empty state says what belongs in a place that has nothing in it yet.

**Use it** for a list before its first item, with a way to add one.

**Use instead:**

- [`ComicStatusView`](status-view.md) when something went wrong.
- [`ComicSkeleton`](skeleton.md) while the content is loading.

## How it is made

`ComicEmptyState(…)`

- `required Widget title`: The primary heading.
- `Widget? body`: The main content of the page or section.
- `Widget? art`: A ComicMark or a ComicThought, for what is missing.
- `Widget? action`: The optional action beside this content.

Used with it: [`ComicButton`](button.md).

## Start a reading list

Add the first book. It replaces the empty state. Remove it to see the original invitation again.

```dart
import 'package:comic_ui/comic_ui.dart';

class StartList extends StatefulWidget {
  const StartList({super.key});
  @override
  State<StartList> createState() => _StartListState();
}

class _StartListState extends State<StartList> {
  bool added = false;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: added
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('A Field Guide'),
                const SizedBox(height: 12),
                ComicButton(
                  child: Text('Remove book'),
                  onPressed: () => setState(() => added = false),
                ),
              ],
            )
          : ComicEmptyState(
              title: Text('No books yet'),
              body: Text('Books you save will appear here.'),
              action: ComicButton(
                child: Text('Add book'),
                onPressed: () => setState(() => added = true),
              ),
            ),
    ),
  );
}
```
