// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  KeycapDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  KeycapDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => KeycapApp(home: home),
    overBar: (body) => KeycapScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: KeycapScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showKeycapBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showKeycapActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) KeycapSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
