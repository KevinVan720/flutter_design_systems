import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

// With a little less room under it than five rows take, a menu opened there all
// the same, its last row cut, though over it there was plenty.
void main() {
  testWidgets('a menu opens where all of its rows have room', (tester) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      OneApp(
        home: Align(
          alignment: const Alignment(0, .45),
          child: OneMenu(
            entries: [
              for (var i = 1; i < 6; i++)
                OneMenuEntry(label: 'Row $i', onPressed: () {}),
            ],
            builder: (context, anchor) =>
                OneButton(onPressed: anchor.toggle, child: const Text('Open')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    final button = tester.getRect(find.text('Open'));
    expect(874 - button.bottom, inInclusiveRange(220, 250));
    expect(tester.getRect(find.text('Row 5')).bottom, lessThan(button.top));
    expect(find.text('Row 1').hitTestable(), findsOneWidget);
    expect(find.text('Row 5').hitTestable(), findsOneWidget);
  });
}
