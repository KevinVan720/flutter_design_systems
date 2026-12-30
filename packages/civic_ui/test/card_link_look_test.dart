import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart' show RawInputDecorator;

Future<void> _show(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    CivicApp(
      home: Align(alignment: Alignment.topLeft, child: child),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("a card with an address alone looks like a link: its title is "
      "a link's", (tester) async {
    final looks = <TextStyle>[];
    for (final press in [() {}, null]) {
      await _show(
        tester,
        CivicCard(
          title: const Text('Parking permit'),
          url: Uri.parse('https://example.com/permit'),
          onPressed: press,
          child: const Text('Valid until May'),
        ),
      );
      final title = tester.renderObject<RenderParagraph>(
        find.text('Parking permit'),
      );
      looks.add(title.text.style!);
    }
    expect(looks.last.color, looks.first.color);
    expect(looks.last.decoration, looks.first.decoration);
  });

  testWidgets('a tick box in a field with an error says it is wrong', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _show(
      tester,
      RawInputDecorator(
        errorText: 'Accept the conditions',
        builder: (context, parts) => parts.control,
        child: CivicCheckbox(
          value: false,
          labelText: 'I accept the conditions',
          onChanged: (_) {},
        ),
      ),
    );
    final box = find.semantics.byPredicate(
      (node) =>
          node.label.contains('I accept the conditions') &&
          node.validationResult == SemanticsValidationResult.invalid,
    );
    expect(box, findsOne);
    handle.dispose();
  });
}
