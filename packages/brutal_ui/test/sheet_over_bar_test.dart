// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  BrutalDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  BrutalDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => BrutalApp(home: home),
    overBar: (body) => BrutalAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      child: BrutalScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showBrutalSheet<void>(
      context: context,
      builder: (context) => BrutalSheet(
        title: const Text('Delivery note'),
        onClose: () => Navigator.pop(context),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showBrutalActionSheet<String>(
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) BrutalSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
