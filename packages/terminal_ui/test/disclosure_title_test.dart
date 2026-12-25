// A fold whose title is more than words is still named by it.
import 'package:terminal_ui/terminal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {double scale = 1}) => TermApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

void main() {
  setUpAll(termLoadFonts);

  testWidgets('a fold whose title is more than words says them', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      _app(
        const TermDisclosure(
          title: Row(children: [Text('Thought for 4 s')]),
          child: Text('steps'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('Thought for 4 s'), findsOne);
    semantics.dispose();
  });
}
