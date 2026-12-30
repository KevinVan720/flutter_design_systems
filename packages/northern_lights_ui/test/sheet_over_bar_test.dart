// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  AuroraDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  AuroraDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => AuroraApp(home: home),
    overBar: (body) => AuroraScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    open: (context, builder) => showAuroraBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showAuroraActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) AuroraSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
