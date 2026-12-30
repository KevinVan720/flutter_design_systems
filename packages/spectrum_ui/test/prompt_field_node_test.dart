import 'package:flutter_test/flutter_test.dart';
import 'package:spectrum_ui/spectrum_ui.dart';

void main() {
  testWidgets(
    'a prompt field is a stop of its own, whatever stands beside it',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        SpectrumApp(
          home: Semantics(
            container: true,
            child: Column(
              children: [
                const Text('Before'),
                SpectrumPromptField(
                  semanticLabel: 'Message Quill',
                  onSubmitted: (_) {},
                  sendLabel: 'Send',
                ),
                const Text('After'),
              ],
            ),
          ),
        ),
      );
      await tester.pump();
      final field = tester.getSemantics(find.byType(EditableText));
      expect(field.flagsCollection.isTextField, isTrue);
      expect(field.label, 'Message Quill');
      expect(
        field.rect.height,
        lessThanOrEqualTo(
          tester.getSize(find.byType(SpectrumPromptField)).height,
        ),
      );
      semantics.dispose();
    },
  );
}
