import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// A long value beside its term, and under it where the text is large.
void main() {
  for (final scale in [1.0, 2.0]) {
    testWidgets('a value keeps in its row at $scale', (tester) async {
      const term = Text('Now'), value = Text('Print it');
      await tester.pumpWidget(
        CyberdeckApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const Center(
            child: SizedBox(
              width: 300,
              child: CyberdeckDescriptionList(
                entries: [CyberdeckDescriptionEntry(term: term, value: value)],
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final list = tester.getRect(find.byType(CyberdeckDescriptionList));
      final words = tester.getRect(find.text(value.data!));
      expect(words.right, lessThanOrEqualTo(list.right - 16));
      expect(
        words.top > tester.getRect(find.textContaining('NOW')).bottom,
        scale > 1,
      );
    });
  }
}
