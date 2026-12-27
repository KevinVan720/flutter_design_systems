// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  ApplianceDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Books'),
  ),
  ApplianceDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testPageKeyboard(
    app: (home) => ApplianceApp(home: home),
    page: (body) => ApplianceScreen(scroll: false, body: body),
    overTabBar: (body) => ApplianceScaffold(
      destinations: _places,
      selectedIndex: 0,
      onSelected: (_) {},
      body: ApplianceScreen(scroll: false, body: body),
    ),
    field: const ApplianceTextField(labelText: 'Comment'),
    footerPage: (body, footer) => ApplianceScreen(footer: footer, body: body),
  );

  testSheetKeyboard(
    app: (home) => ApplianceApp(home: home),
    open: (context, builder) => showApplianceBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const ApplianceTextField(labelText: 'Comment'),
  );
}
