// A tab bar is as wide as the words its tabs draw, whatever a screen reader
// hears for them, and those words stand on one line. It was measured by what is
// heard, and a tab with a span stood a pixel higher.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a tab heard with more words is as wide as the ones it draws', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1200, 800);
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    Future<Offset> placeOf(Text tab) async {
      await tester.pumpWidget(
        ClayApp(
          home: Center(
            child: ClayTabBar(
              tabs: [const Text('Talk'), tab],
              selectedIndex: 0,
              onTap: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getTopLeft(
        find.byWidgetPredicate(
          (widget) =>
              widget is RichText &&
              widget.text.toPlainText(includeSemanticsLabels: false) ==
                  'Tasks 2',
        ),
      );
    }

    final plain = await placeOf(const Text('Tasks 2'));
    final heard = await placeOf(
      const Text.rich(
        TextSpan(text: 'Tasks 2', semanticsLabel: 'Tasks, 2 wait for you'),
      ),
    );
    expect(heard.dx, moreOrLessEquals(plain.dx, epsilon: 1));
    expect(heard.dy, moreOrLessEquals(plain.dy, epsilon: .1));
    expect(find.bySemanticsLabel(RegExp('Tasks, 2 wait for you')), findsOne);
    handle.dispose();
  });
}
