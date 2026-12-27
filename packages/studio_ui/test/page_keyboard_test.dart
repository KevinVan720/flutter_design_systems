// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  StudioDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  StudioDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => StudioApp(home: home),
    page: (body) => StudioScreen(scroll: false, body: body),
    overTabBar: (body) => StudioAppShell(
      destinations: _places,
      selectedIndex: 0,
      onSelected: (_) {},
      child: StudioScreen(scroll: false, body: body),
    ),
    field: const StudioTextField(labelText: 'Comment'),
    footerPage: (body, footer) => StudioScreen(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => StudioApp(home: home),
    open: (context, builder) => showStudioBottomSheet<void>(
      context: context,
      title: 'New task',
      builder: builder,
    ),
    field: const StudioTextField(labelText: 'Comment'),
  );
}
