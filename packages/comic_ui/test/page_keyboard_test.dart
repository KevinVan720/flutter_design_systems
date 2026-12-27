// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:comic_ui/comic_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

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
  testPageKeyboard(
    app: (home) => ComicApp(home: home),
    page: (body) => ComicScaffold(scroll: false, body: body),
    overTabBar: (body) => ComicAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: ComicScaffold(scroll: false, body: body),
    ),
    field: const ComicTextField(labelText: 'Comment'),
    footerPage: (body, footer) => ComicScaffold(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => ComicApp(home: home),
    open: (context, builder) => showComicBottomSheet<void>(
      context,
      builder: (context) => ComicBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    field: const ComicTextField(labelText: 'Comment'),
  );
}
