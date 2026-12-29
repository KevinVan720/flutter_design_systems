// On the web with semantics on, a Tab that Flutter lets go at an app's last stop
// would go on to another of the app's own elements. The first part that shows
// the keyboard's focus opens the way out in the page
// (internal/tab_way_out.dart); off the web there is nothing to open.
// tab_way_out_page_test.dart goes through it in a browser.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/tab_way_out.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

Widget _button() => Center(
  child: RawButton(
    onPressed: () {},
    builder: (context, states, _) => const Text('Save'),
  ),
);

void main() {
  var opened = 0;
  final open = RawTabWayOut.open;
  final onWeb = RawTabWayOut.onWeb;
  setUp(() {
    opened = 0;
    RawTabWayOut.reset();
    RawTabWayOut.open = () => opened++;
  });
  tearDown(() {
    RawTabWayOut.open = open;
    RawTabWayOut.onWeb = onWeb;
    RawTabWayOut.reset();
  });

  testWidgets('on the web the first part that shows a focus opens it, once', (
    tester,
  ) async {
    RawTabWayOut.onWeb = true;
    await tester.pumpWidget(harness(const SizedBox()));
    expect(opened, 0);
    await tester.pumpWidget(harness(_button()));
    expect(opened, 1);
    await tester.pumpWidget(harness(const SizedBox()));
    await tester.pumpWidget(harness(_button()));
    expect(opened, 1);
  });

  testWidgets('off the web nothing is opened', (tester) async {
    RawTabWayOut.onWeb = false;
    await tester.pumpWidget(harness(_button()));
    expect(opened, 0);
  });
}
