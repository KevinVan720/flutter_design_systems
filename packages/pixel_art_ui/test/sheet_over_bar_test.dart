// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  PixelDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  PixelDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => PixelApp(home: home),
    overBar: (body) => PixelScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    open: (context, builder) => showPixelBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showPixelActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PixelSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );
}
