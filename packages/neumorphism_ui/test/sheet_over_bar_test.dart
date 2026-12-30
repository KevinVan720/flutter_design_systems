// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  NeumorphicDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Books'),
  ),
  NeumorphicDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => NeumorphicApp(home: home),
    overBar: (body) => NeumorphicAppShell(
      destinations: _places,
      branches: [
        (_) => NeumorphicScaffold(scroll: false, body: body),
        (_) => NeumorphicScaffold(scroll: false, body: body),
      ],
    ),
    open: (context, builder) => showNeumorphicBottomSheet<void>(
      context,
      builder: (context) => NeumorphicBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showNeumorphicActionSheet<String>(
      context,
      title: 'Move to',
      actions: [
        for (final row in rows)
          NeumorphicActionSheetAction(row, label: Text(row)),
      ],
    ),
  );
}
