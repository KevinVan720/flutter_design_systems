import 'package:brutal_ui/brutal_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('page dots have room in a place narrower than all of them', (
    tester,
  ) async {
    var page = 0;
    await tester.pumpWidget(
      BrutalApp(
        theme: BrutalThemeData.light(),
        home: Center(
          child: SizedBox(
            width: 200,
            child: StatefulBuilder(
              builder: (context, setState) => BrutalPageDots(
                pageCount: 9,
                page: page,
                onPageChanged: (i) => setState(() => page = i),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    final dots = find.byType(BrutalPageDots);
    expect(tester.getSize(dots).width, lessThanOrEqualTo(200));
    await tester.tapAt(tester.getRect(dots).centerRight - const Offset(8, 0));
    await tester.pumpAndSettle();
    expect(page, 8);
  });
}
