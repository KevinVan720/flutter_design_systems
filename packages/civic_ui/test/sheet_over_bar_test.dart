// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:civic_ui/civic_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  CivicNavigationDestination(
    icon: SizedBox.square(dimension: 20),
    label: 'Books',
  ),
  CivicNavigationDestination(
    icon: SizedBox.square(dimension: 20),
    label: 'Settings',
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => CivicApp(home: home),
    overBar: (body) => CivicAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      child: CivicScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showCivicBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showCivicActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) CivicActionSheetAction(label: row, value: row),
      ],
    ),
  );
}
