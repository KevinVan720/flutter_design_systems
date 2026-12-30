// On a phone a sheet and an action sheet cover the navigation bar.
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  testSheetOverBar(
    app: (home) => FrostedApp(home: home),
    overBar: _overTabBar,
    open: (context, builder) => showFrostedBottomSheet<void>(
      context,
      builder: (context) => FrostedBottomSheet(
        title: const Text('New task'),
        child: builder(context),
      ),
    ),
    openActions: (context, rows) => showFrostedActionSheet<String>(
      context,
      builder: (_) => FrostedActionSheet<String>(
        title: const Text('Move to'),
        actions: [
          for (final row in rows)
            FrostedActionSheetAction(Text(row), value: row),
        ],
      ),
    ),
  );
}

Widget _overTabBar(Widget body) {
  Widget page(BuildContext context) =>
      FrostedScaffold(scroll: false, body: body);
  return FrostedAppShell(
    destinations: const [
      FrostedNavItem(Icon(FrostedGlyphs.house), Text('Books')),
      FrostedNavItem(Icon(FrostedGlyphs.add), Text('Add')),
    ],
    branches: [page, (context) => const SizedBox()],
  );
}
