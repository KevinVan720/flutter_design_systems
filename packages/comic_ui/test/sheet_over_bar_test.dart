// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  ComicNavItem(
    label: 'Books',
    short: 'Books',
    icon: SizedBox.square(dimension: 20),
  ),
  ComicNavItem(
    label: 'Settings',
    short: 'Settings',
    icon: SizedBox.square(dimension: 20),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => ComicApp(home: home),
    overBar: (body) => ComicAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: ComicScaffold(scroll: false, body: body),
    ),
    open: (context, builder) => showComicBottomSheet<void>(
      context,
      builder: (context) => ComicBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showComicActionSheet<String>(
      context,
      title: const Text('Move to'),
      actions: [for (final row in rows) ComicSheetAction(row, value: row)],
    ),
  );
}
