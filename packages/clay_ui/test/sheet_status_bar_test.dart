// A sheet keeps clear of a phone's status bar under the tallest keyboard too.
import 'dart:async';

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a long sheet over a keyboard of 440', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 874)
      ..padding = const FakeViewPadding(top: 62)
      ..viewPadding = const FakeViewPadding(top: 62, bottom: 34)
      ..viewInsets = const FakeViewPadding(bottom: 440);
    addTearDown(tester.view.reset);
    late BuildContext page;
    await tester.pumpWidget(
      ClayApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    unawaited(
      showClayBottomSheet<void>(
        context: page,
        title: 'New task',
        builder: (_) => const SizedBox(height: 900, child: Text('The form')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('The form'), findsOneWidget);
    await tester.tapAt(const Offset(201, 58));
    await tester.pumpAndSettle();
    expect(find.text('The form'), findsNothing);
  });
}
