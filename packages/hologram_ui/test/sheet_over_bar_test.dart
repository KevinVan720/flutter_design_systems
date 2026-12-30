// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  HologramDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  HologramDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => HologramApp(home: home),
    overBar: (body) => HologramScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    open: (context, builder) => showHologramBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showHologramActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          HologramSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
