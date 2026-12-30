// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  LacquerDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Books'),
  ),
  LacquerDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => LacquerApp(home: home),
    overBar: (body) => LacquerScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: LacquerScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showLacquerBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showLacquerActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          LacquerSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
