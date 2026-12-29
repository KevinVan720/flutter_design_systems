import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

// A boxed tab holds its name in the middle of its box; an underlined one keeps
// it at the top, over the bar.
void main() {
  Future<void> pump(WidgetTester tester, CivicTabForm form) =>
      tester.pumpWidget(
        CivicApp(
          theme: CivicThemeData.light().copyWith(
            tabForm: form,
            // Letters lower than the tab, as a style's own can be.
            tabStyle: const CivicStyle(
              textStyle: WidgetStatePropertyAll(TextStyle(height: 1)),
            ),
          ),
          home: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 360,
              child: CivicTabBar(
                tabs: const [
                  CivicTab(label: Text('Details')),
                  CivicTab(
                    label: Text('Comments'),
                    icon: SizedBox.square(dimension: 20),
                  ),
                ],
                selectedIndex: 0,
                onTap: (_) {},
              ),
            ),
          ),
        ),
      );

  double off(WidgetTester tester, String name) =>
      tester.getCenter(find.text(name).last).dy -
      tester.getCenter(find.byType(CivicTabBar)).dy;

  testWidgets('a boxed tab has its name in the middle', (tester) async {
    await pump(tester, CivicTabForm.boxed);
    expect(off(tester, 'Details'), closeTo(0, .75));
    expect(off(tester, 'Comments'), closeTo(0, .75));
  });

  testWidgets('an underlined tab keeps its name at the top', (tester) async {
    await pump(tester, CivicTabForm.underlined);
    expect(off(tester, 'Details'), lessThan(-1));
  });
}
