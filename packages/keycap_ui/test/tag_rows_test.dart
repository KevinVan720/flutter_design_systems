import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

/// The rows of a tag input stand equally far apart, the one the entry is on
/// too.
void main() {
  const tags = ['Planning', 'Review', 'Fieldwork', 'Press', 'Map', 'Trails'];

  Future<void> show(
    WidgetTester tester,
    List<String> values,
    double scale,
  ) async {
    await tester.pumpWidget(
      KeycapApp(
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: scale,
          maxScaleFactor: scale,
          child: Center(
            child: SizedBox(
              width: 260,
              child: KeycapTagInput<String>(
                values: values,
                options: tags,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final scale in [1.0, 1.5]) {
    testWidgets(
      'rows of tags stand equally far apart, text $scale',
      variant: const TargetPlatformVariant({
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      }),
      (tester) async {
        for (var many = 3; many <= tags.length; many++) {
          await show(tester, tags.take(many).toList(), scale);
          final lines = {
            for (final tag in tags.take(many))
              tester.getRect(find.text(tag)).center.dy.round(),
            tester.getRect(find.byType(EditableText)).center.dy.round(),
          }.toList()..sort();
          // The entry's words stand a pixel off a tag's at the most.
          final rows = [
            for (final (at, line) in lines.indexed)
              if (at == 0 || line - lines[at - 1] > 3) line,
          ];
          expect(rows.length, greaterThan(1));
          final apart = [
            for (var i = 1; i < rows.length; i++) rows[i] - rows[i - 1],
          ];
          expect(
            apart.every((step) => (step - apart.first).abs() <= 1),
            isTrue,
            reason: '$many tags: $apart',
          );
        }
      },
    );
  }

  testWidgets('a tag leaves the field as high as it is empty', (tester) async {
    await show(tester, const [], 1);
    final empty = tester.getSize(find.byType(KeycapTagInput<String>));
    await show(tester, const ['Map'], 1);
    expect(tester.getSize(find.byType(KeycapTagInput<String>)), empty);
  });
}
