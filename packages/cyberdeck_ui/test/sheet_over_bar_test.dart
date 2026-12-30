// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  CyberdeckDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Books'),
  ),
  CyberdeckDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => CyberdeckApp(home: home),
    overBar: (body) => CyberdeckScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: CyberdeckScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showCyberdeckBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showCyberdeckActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          CyberdeckActionSheetItem(label: Text(row), onPressed: () {}),
      ],
    ),
  );
}
