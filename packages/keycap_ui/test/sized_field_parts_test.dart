// A text field whose style gives it a size keeps its parts apart for a screen
// reader: the entry, and the key at its end.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

void main() {
  for (final (name, style) in [
    ('its own size', null),
    ('a small size', KeycapStyle.from(fixedSize: const Size(240, 24))),
    ('a least height', KeycapStyle.from(minimumSize: const Size(0, 56))),
  ]) {
    testWidgets('the entry and its key are heard apart: $name', (tester) async {
      final semantics = tester.ensureSemantics();
      var shown = false;
      await tester.pumpWidget(
        KeycapApp(
          home: Center(
            child: SizedBox(
              width: 300,
              child: StatefulBuilder(
                builder: (context, setState) => KeycapTextField(
                  semanticLabel: 'Password',
                  style: style,
                  obscureText: !shown,
                  trailing: KeycapIconButton(
                    icon: const Text('S'),
                    semanticLabel: 'Show',
                    onPressed: () => setState(() => shown = !shown),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final entry = find.semantics.byPredicate(
        (node) =>
            !node.isMergedIntoParent &&
            node.getSemanticsData().flagsCollection.isTextField,
        describeMatch: (_) => 'a text field',
      );
      expect(entry, findsOne);
      expect(entry.evaluate().single.getSemanticsData().label, 'Password');
      final key = find.semantics.byPredicate(
        (node) =>
            !node.isMergedIntoParent && node.getSemanticsData().label == 'Show',
        describeMatch: (_) => 'the key',
      );
      expect(key, findsOne);
      expect(
        key.evaluate().single.getSemanticsData().flagsCollection.isButton,
        isTrue,
      );
      tester.semantics.tap(key);
      await tester.pumpAndSettle();
      expect(shown, isTrue);
      semantics.dispose();
    });
  }
}
