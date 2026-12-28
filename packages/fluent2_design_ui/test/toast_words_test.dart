// A toast is as wide as its words and its action need, also where no toaster
// holds it.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawWidgetsLocalizations;
import 'package:ui_core_test/toast.dart';

void main() {
  testToast(
    app: (home) => Fluent2App(home: home),
    show: (context, message, action) => showFluent2Toast(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
  );

  for (final (window, most) in const [(402.0, 370.0), (1200.0, 292.0)]) {
    testWidgets('a toast without a toaster is as wide as its words need, in a '
        'window ${window.round()} wide', (tester) async {
      tester.view
        ..physicalSize = Size(window, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const page = ValueKey('page');
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          localizationsDelegates: const [
            RawWidgetsLocalizations.delegate,
            Fluent2Localizations.delegate,
          ],
          builder: (context, child) =>
              Fluent2Theme(data: Fluent2ThemeData.lapis(), child: child!),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: const SizedBox.expand(key: page),
        ),
      );
      Future<Rect> shown(String message) async {
        showFluent2Toast(
          tester.element(find.byKey(page)),
          message,
          actionLabel: 'Undo',
          onAction: () {},
        );
        await tester.pumpAndSettle();
        return tester.getRect(find.byType(Fluent2Toast));
      }

      final short = await shown('Kept');
      final long = await shown('The three new names stay in the field guide');
      expect(short.width, lessThan(most - 40));
      expect(long.width, most);
      if (window < 600) {
        expect(short.center.dx, moreOrLessEquals(window / 2));
      } else {
        expect(short.right, long.right);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
