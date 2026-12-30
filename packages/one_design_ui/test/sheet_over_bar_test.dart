// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  OneDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  OneDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => OneApp(home: home),
    overBar: (body) => OneScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: OneScreen.custom(child: SafeArea(child: body)),
    ),
    open: (context, builder) => showOneBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showOneActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [for (final row in rows) OneSheetAction(row, onPressed: () {})],
    ),
  );
}
