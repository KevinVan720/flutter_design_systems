// A long action sheet keeps clear of a phone's status bar.
import 'dart:async';

import 'package:one_design_ui/one_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('forty actions end under the clock', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874)
      ..padding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const OneApp(home: SizedBox.expand(key: ValueKey('page'))),
    );
    unawaited(
      showOneActionSheet(
        context: tester.element(find.byKey(const ValueKey('page'))),
        title: const Text('Move to'),
        actions: [
          for (var i = 0; i < 40; i++)
            OneSheetAction('Place $i', onPressed: () {}),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getRect(find.text('Move to')).top, greaterThan(62));
    await tester.tapAt(const Offset(201, 56));
    await tester.pumpAndSettle();
    expect(find.text('Move to'), findsNothing);
  });
}
