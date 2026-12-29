// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  Fluent2NavItem(SizedBox.square(dimension: 20), 'Books'),
  Fluent2NavItem(SizedBox.square(dimension: 20), 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => Fluent2App(home: home),
    overBar: (body) => Fluent2AppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: Fluent2Scaffold(scroll: false, body: body),
    ),
    open: (context, builder) => showFluent2BottomSheet<void>(
      context,
      builder: (context) => Fluent2BottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showFluent2ActionSheet<String>(
      context,
      title: 'Move to',
      actions: [for (final row in rows) Fluent2ActionSheetAction(row, row)],
    ),
  );
}
