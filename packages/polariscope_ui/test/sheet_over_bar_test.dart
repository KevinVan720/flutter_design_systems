// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  PolariscopeDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  PolariscopeDestination(
    icon: SizedBox.square(dimension: 20),
    label: 'Settings',
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => PolariscopeApp(home: home),
    overBar: (body) => PolariscopeScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    open: (context, builder) => showPolariscopeBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showPolariscopeActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PolariscopeSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
