// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  RetroDesktopNavItem(
    label: 'Books',
    short: 'Books',
    icon: SizedBox.square(dimension: 20),
  ),
  RetroDesktopNavItem(
    label: 'Settings',
    short: 'Settings',
    icon: SizedBox.square(dimension: 20),
  ),
];

void main() {
  testSheetOverBar(
    app: (home) => RetroDesktopApp(home: home),
    overBar: (body) => RetroDesktopAppShell(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: RetroDesktopScaffold(scroll: false, body: body),
    ),
    open: (context, builder) => showRetroDesktopBottomSheet<void>(
      context,
      builder: (context) => RetroDesktopBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showRetroDesktopActionSheet(
      context,
      title: 'Move to',
      actions: [
        for (final row in rows)
          RetroDesktopActionSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}
