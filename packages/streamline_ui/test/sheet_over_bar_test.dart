// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:streamline_ui/streamline_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  StreamlineDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  StreamlineDestination(
    icon: SizedBox.square(dimension: 20),
    label: 'Settings',
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => StreamlineApp(home: home),
    overBar: (body) => StreamlineScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    open: (context, builder) => showStreamlineBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showStreamlineActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) StreamlineSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
