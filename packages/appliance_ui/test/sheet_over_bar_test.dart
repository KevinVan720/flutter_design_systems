// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  ApplianceDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Books'),
  ),
  ApplianceDestination(
    icon: SizedBox.square(dimension: 20),
    label: Text('Settings'),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => ApplianceApp(home: home),
    overBar: (body) => ApplianceScaffold(
      destinations: _places,
      selectedIndex: 0,
      onSelected: (_) {},
      body: ApplianceScreen(scroll: false, body: body),
    ),
    open: (context, builder) => showApplianceBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showApplianceActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          ApplianceSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
