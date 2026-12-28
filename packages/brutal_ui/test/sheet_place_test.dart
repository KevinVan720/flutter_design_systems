// Where a sheet stands: in the middle of a wide window, at the foot of a phone's.
import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/sheet.dart';

void main() {
  Widget app(Widget home) =>
      BrutalApp(debugShowCheckedModeBanner: false, home: home);
  Widget field(TextEditingController controller, FocusNode focus) =>
      BrutalTextField(
        labelText: 'Note',
        controller: controller,
        focusNode: focus,
      );

  void sheet(BuildContext context, WidgetBuilder builder, double? from) =>
      showBrutalSheet<void>(
        context: context,
        dialogFrom: from,
        builder: (context) => BrutalSheet(
          title: const Text('Delivery note'),
          onClose: () => Navigator.pop(context),
          child: builder(context),
        ),
      );
  testSheetPlace(
    app: app,
    open: (context, builder) => showBrutalSheet<void>(
      context: context,
      builder: (context) => BrutalSheet(
        title: const Text('Delivery note'),
        onClose: () => Navigator.pop(context),
        child: builder(context),
      ),
    ),
    openAtFoot: (context, builder) => sheet(context, builder, null),
    field: field,
  );

  void page(BuildContext context, WidgetBuilder builder, double? from) =>
      Navigator.of(context, rootNavigator: true).push(
        BrutalSheetPage<void>(
          drawer: true,
          dialogFrom: from,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Builder(builder: builder),
          ),
        ).createRoute(context),
      );
  testSheetPlace(
    name: "a router's sheet",
    app: app,
    open: (context, builder) => page(context, builder, 600),
    openAtFoot: (context, builder) => page(context, builder, null),
    field: field,
  );

  testWidgets('an action sheet stands where a sheet does', (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final (window, from, middle) in [
      (const Size(1440, 900), 600.0, true),
      (const Size(1440, 900), null, false),
      (const Size(402, 900), 600.0, false),
    ]) {
      tester.view.physicalSize = window;
      await tester.pumpWidget(
        KeyedSubtree(key: UniqueKey(), child: app(const SizedBox.expand())),
      );
      showBrutalActionSheet<int>(
        context: tester.element(find.byType(SizedBox).last),
        title: 'Delivery note',
        dialogFrom: from,
        actions: const [BrutalSheetAction(label: Text('Pin'), value: 1)],
      ).ignore();
      await tester.pumpAndSettle();
      final sheet = tester.getRect(find.byType(BrutalSheet));
      expect(
        sheet.center.dy,
        middle ? closeTo(450, 1) : greaterThan(650),
        reason: '$window from $from',
      );
    }
  });
}
