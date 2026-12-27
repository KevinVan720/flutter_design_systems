// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  NeumorphicDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Books'),
  ),
  NeumorphicDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => NeumorphicApp(home: home),
    page: (body) => NeumorphicScaffold(scroll: false, body: body),
    overTabBar: (body) => NeumorphicAppShell(
      destinations: _places,
      branches: [
        (_) => NeumorphicScaffold(scroll: false, body: body),
        (_) => NeumorphicScaffold(scroll: false, body: body),
      ],
    ),
    field: const NeumorphicTextField(labelText: 'Comment'),
    footerPage: (body, footer) =>
        NeumorphicScaffold(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => NeumorphicApp(home: home),
    open: (context, builder) => showNeumorphicBottomSheet<void>(
      context,
      builder: (context) => NeumorphicBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    field: const NeumorphicTextField(labelText: 'Comment'),
  );
}
