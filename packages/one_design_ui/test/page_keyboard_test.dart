// What stands at the foot of a page stands over a phone's keyboard, with a tab bar under the page and without.
// Its sheet keeps clear of the status bar.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/page_keyboard.dart';

const _places = [
  OneDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  OneDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testPageKeyboard(
    app: (home) => OneApp(home: home),
    page: (body) => OneScreen.custom(child: SafeArea(child: body)),
    overTabBar: (body) => OneScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: OneScreen.custom(child: SafeArea(child: body)),
    ),
    field: const OneTextField(labelText: 'Comment'),
    footerPage: (body, footer) => OneScreen(
      slivers: [SliverToBoxAdapter(child: body)],
      foot: footer,
    ),
  );

  testSheetKeyboard(
    app: (home) => OneApp(home: home),
    open: (context, builder) => showOneBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const OneTextField(labelText: 'Comment'),
  );
}
