// The chosen part of a choice keeps its face under the pointer. Another one's
// name takes full ink, with nothing laid under it (names_under_mouse_test.dart):
// the control stands where tabs do.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';

import 'support/plain_page.dart';

Widget _page(Brightness brightness, Widget child) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: ledgerPages,
  debugShowCheckedModeBanner: false,
  builder: (context, page) =>
      LedgerHost(currency: 'USD', brightness: brightness, child: page!),
  home: Center(child: child),
);

final _controls = <String, Widget>{
  'segmented control': LedgerSegmentedControl(
    options: const ['Week', 'Month', 'Year'],
    value: 'Week',
    onChanged: (_) {},
  ),
};

void main() {
  for (final MapEntry(key: name, value: control) in _controls.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('$name: the chosen part keeps its face, '
          '${brightness.name}', (tester) async {
        final strategy = FocusManager.instance.highlightStrategy;
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.alwaysTraditional;
        addTearDown(() => FocusManager.instance.highlightStrategy = strategy);
        await tester.pumpWidget(
          _page(
            brightness,
            RepaintBoundary(key: const Key('control'), child: control),
          ),
        );
        await tester.pumpAndSettle();

        Future<Uint8List> drawn() async => (await tester.runAsync(() async {
          final image = await tester
              .renderObject<RenderRepaintBoundary>(
                find.byKey(const Key('control')),
              )
              .toImage();
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!.buffer.asUint8List();
        }))!;

        final rest = await drawn();
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Week')));
        await tester.pumpAndSettle();
        expect(listEquals(await drawn(), rest), isTrue, reason: 'the chosen');
        await mouse.moveTo(tester.getCenter(find.text('Month')));
        await tester.pumpAndSettle();
        expect(listEquals(await drawn(), rest), isFalse, reason: 'another');
      });
    }
  }
}
