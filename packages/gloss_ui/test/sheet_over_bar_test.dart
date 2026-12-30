// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:gloss_ui/gloss_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  GlossDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  GlossDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => GlossApp(home: home),
    overBar: (body) => GlossAppShell(
      destinations: _places,
      branches: [
        (_) => GlossScreen(scroll: false, body: body),
        (_) => GlossScreen(scroll: false, body: body),
      ],
    ),
    open: (context, builder) => showGlossSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showGlossActionSheet<String>(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) GlossSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
