# Scroll area: `TermScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`TermPagination`](pagination.md) for a long list in numbered pages.
- [`TermFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`TermScrollArea(…)`

- `required ScrollController controller`: The scroll position shared with the child scroll view.
- `required Widget child`: Supplies the contents of the component.
- `Axis axis = Axis.vertical`: The direction the content scrolls.
- `RawScrollbarVisibility visibility = RawScrollbarVisibility.auto`: Controls when the scrollbar is visible.
- `String? semanticLabel`: Names the component for a screen reader.

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class BrowseStops extends StatefulWidget {
  const BrowseStops({super.key});
  @override
  State<BrowseStops> createState() => _BrowseStopsState();
}

class _BrowseStopsState extends State<BrowseStops> {
  final scroll = ScrollController();
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SizedBox(
      height: 150,
      child: TermScrollArea(
        controller: scroll,
        semanticLabel: 'Route stops',
        child: ListView(
          controller: scroll,
          children: [
            for (var stop = 1; stop <= 12; stop++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('Stop $stop'),
              ),
          ],
        ),
      ),
    ),
  );
}
```
