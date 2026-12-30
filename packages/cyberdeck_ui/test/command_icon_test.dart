// A command stands in the search window with its icon and its own words.
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _sign = ValueKey('sign');

void main() {
  testWidgets('a command is drawn with its icon and its own words', (
    tester,
  ) async {
    await tester.pumpWidget(
      CyberdeckApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: Builder(
            builder: (context) => CyberdeckButton(
              onPressed: () => showCyberdeckCommandPalette(
                context: context,
                commands: [
                  RawCommand(
                    label: 'Descale',
                    labelWidget: const Text('Descale the kettle'),
                    leading: const SizedBox.square(key: _sign, dimension: 16),
                    onPressed: () {},
                  ),
                ],
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(CyberdeckButton));
    await tester.pumpAndSettle();
    final sign = tester.getRect(find.byKey(_sign));
    final words = tester.getRect(find.text('Descale the kettle'));
    expect(find.text('Descale'), findsNothing);
    expect(sign.right, lessThan(words.left));
    expect((sign.center.dy - words.center.dy).abs(), lessThan(2));
  });
}
