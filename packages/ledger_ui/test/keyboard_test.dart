// The command palette's field stays where it opened as its list gets shorter.
import 'package:flutter_test/flutter_test.dart';
import 'package:ledger_ui/ledger_ui.dart';
import 'package:ui_core/ui_core.dart' show RawCommand;
import 'package:ui_core_test/ui_core_test.dart';

Widget _app(Widget home) =>
    LedgerApp(currency: 'EUR', debugShowCheckedModeBanner: false, home: home);

Widget _button(String label, VoidCallback onPressed) =>
    LedgerButton(Text(label), onPressed: onPressed);

void main() {
  testWidgets("the command palette's field stays where it opened", (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _app(
        Center(
          child: Builder(
            builder: (context) => KeyedSubtree(
              key: const ValueKey('open'),
              child: _button(
                'Open',
                () => LedgerCommandPalette.show(
                  context,
                  commands: [
                    for (var i = 0; i < 12; i++)
                      RawCommand(label: 'Command $i', onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
    expect(
      await tester.runDesignCheck(
        const DesignPaletteFieldCheck(queries: ['11', 'zzzz']),
      ),
      hasNoDesignProblems,
    );
  });
}
