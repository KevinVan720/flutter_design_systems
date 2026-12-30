// A command stands in the search window with its icon.
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  testWidgets('a command is drawn with its icon', (tester) async {
    await tester.pumpWidget(
      TermApp(
        debugShowCheckedModeBanner: false,
        home: Center(
          child: Builder(
            builder: (context) => TermButton(
              label: const Text('open'),
              onPressed: () => showTermCommandPalette(
                context: context,
                commands: [
                  RawCommand(
                    label: 'deploy to staging',
                    leading: const Text('@'),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TermButton));
    await tester.pumpAndSettle();
    final sign = tester.getRect(find.text('@'));
    final words = tester.getRect(
      find.text('deploy to staging', findRichText: true),
    );
    expect(sign.right, lessThan(words.left));
    expect((sign.top - words.top).abs(), lessThan(1));
  });
}
