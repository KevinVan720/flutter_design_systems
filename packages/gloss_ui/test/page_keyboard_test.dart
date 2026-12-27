// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  GlossDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  GlossDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => GlossApp(home: home),
    page: (body) => GlossScreen(scroll: false, body: body),
    overTabBar: (body) => GlossAppShell(
      destinations: _places,
      branches: [
        (_) => GlossScreen(scroll: false, body: body),
        (_) => GlossScreen(scroll: false, body: body),
      ],
    ),
    field: const GlossTextField(labelText: 'Comment'),
    footerPage: (body, footer) => GlossScreen(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => GlossApp(home: home),
    open: (context, builder) => showGlossSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const GlossTextField(labelText: 'Comment'),
  );
}
