// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  SketchDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  SketchDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => SketchApp(home: home),
    page: (body) => SketchScreen(scroll: false, body: body),
    overTabBar: (body) => SketchScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: SketchScreen(scroll: false, body: body),
    ),
    field: const SketchTextField(labelText: 'Comment'),
    footerPage: (body, footer) => SketchScreen(footer: footer, body: body),
  );
}
