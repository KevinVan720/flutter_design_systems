# Scroll area: `ApplianceScrollArea`

A scroll area keeps long content in a part of the page that scrolls by itself.

**Use it** when what is around it has to stay in view.

**Use instead:**

- [`AppliancePagination`](pagination.md) for a long list in numbered pages.
- [`ApplianceCarousel`](carousel.md) for a few items people look at one at a time.
- [`ApplianceFollowEnd`](follow-end.md) for rows that keep coming at the end, such as a chat.

## How it is made

`ApplianceScrollArea(…)`

- `ScrollController? controller`: The controller, which the scroll view in `child` must use too; you create it and dispose it.
- `required Widget child`: The scroll view.
- `Axis axis = Axis.vertical`: The direction in which it scrolls.
- `String? semanticLabel`: The name for a screen reader.

## Browse the stops

Scroll from Stop 1 to Stop 12 and back. The surrounding page stays in place while the stops move.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      child: ApplianceScrollArea(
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
