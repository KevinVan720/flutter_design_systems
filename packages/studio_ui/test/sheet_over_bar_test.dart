// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  StudioDestination(icon: SizedBox.square(dimension: 20), label: Text('Books')),
  StudioDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => StudioApp(home: home),
    overBar: (body) => StudioAppShell(
      destinations: _places,
      selectedIndex: 0,
      onSelected: (_) {},
      child: StudioScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showStudioBottomSheet<void>(
      context: context,
      title: 'New task',
      builder: builder,
    ),
    openActions: (context, rows) => showStudioActionSheet<String>(
      context: context,
      title: 'Move to',
      actions: [
        for (final row in rows) StudioSheetAction(label: Text(row), value: row),
      ],
    ),
  );
}
