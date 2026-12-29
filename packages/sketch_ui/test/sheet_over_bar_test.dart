// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  SketchDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  SketchDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => SketchApp(home: home),
    overBar: (body) => SketchScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: SketchScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showSketchBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showSketchActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) SketchSheetAction(label: row, value: row),
      ],
    ),
  );
}
