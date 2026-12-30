// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  CarbonDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  CarbonDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => CarbonApp(home: home),
    overBar: (body) => CarbonScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: CarbonScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showCarbonBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showCarbonActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CarbonSheetAction(label: row, value: row),
      ],
    ),
  );
}
