// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:clay_ui/clay_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  ClayDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  ClayDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => ClayApp(home: home),
    overBar: (body) => ClayScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: ClayScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showClayBottomSheet<void>(
      context: context,
      title: 'New task',
      builder: builder,
    ),
    openActions: (context, rows) => showClayActionSheet<String>(
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) ClaySheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
