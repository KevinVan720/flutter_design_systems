import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

void main() {
  testWidgets(
    'a search field is a stop of its own, whatever stands beside it',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        GlossApp(
          home: Semantics(
            container: true,
            child: const Column(
              children: [
                Text('Before'),
                GlossSearchField(hintText: 'Find a task'),
                Text('After'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      final field = tester.getSemantics(find.byType(EditableText));
      expect(field.flagsCollection.isTextField, isTrue);
      expect(field.label, 'Find a task');
      expect(
        field.rect.height,
        lessThanOrEqualTo(tester.getSize(find.byType(GlossSearchField)).height),
      );
      semantics.dispose();
    },
  );
}
