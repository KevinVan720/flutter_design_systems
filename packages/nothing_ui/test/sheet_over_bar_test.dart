// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  NothingDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  NothingDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => NothingApp(home: home),
    overBar: (body) => NothingScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: SafeArea(child: body),
    ),
    open: (context, builder) => showNothingBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showNothingActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) NothingSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
