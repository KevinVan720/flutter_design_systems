// A press on a code field, and on a button that has a tooltip, stays on it.
// What lay behind them heard it, too.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<int> pressOver(
    WidgetTester tester,
    Widget control,
    Finder what,
  ) async {
    var heard = 0;
    await tester.pumpWidget(
      CyberdeckApp(
        home: Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => heard++,
              ),
            ),
            Center(child: SizedBox(width: 320, child: control)),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(4, 4));
    expect(heard, 1, reason: 'beside the control it is heard');
    await tester.tap(what);
    await tester.pumpAndSettle();
    return heard - 1;
  }

  testWidgets('a code field', (tester) async {
    expect(
      await pressOver(
        tester,
        const CyberdeckOtpField(length: 4),
        find.byType(CyberdeckOtpField),
      ),
      0,
    );
  });

  testWidgets('a button with a tooltip', (tester) async {
    expect(
      await pressOver(
        tester,
        CyberdeckTooltip(
          message: 'Send it now',
          child: CyberdeckButton(onPressed: () {}, child: const Text('Send')),
        ),
        find.byType(CyberdeckButton),
      ),
      0,
    );
  });
}
