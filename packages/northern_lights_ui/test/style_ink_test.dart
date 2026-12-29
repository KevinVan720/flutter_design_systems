// The words a style colours: the names of the steps.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

const _ink = Color(0xFF7A1FA2), _here = Color(0xFF00705A);

/// The colour of the words [text].
Color? _colorOf(WidgetTester tester, String text) => tester
    .renderObject<RenderParagraph>(find.text(text, findRichText: true).first)
    .text
    .style
    ?.color;

void main() {
  testWidgets('the names of the steps', (tester) async {
    await show(
      tester,
      AuroraStepProgress(
        steps: const ['Cart', 'Address', 'Review'],
        currentStep: 1,
        style: AuroraStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected) ? _here : _ink,
          ),
        ),
      ),
    );
    expect(_colorOf(tester, 'Cart'), _ink);
    expect(_colorOf(tester, 'Address'), _here);
    expect(_colorOf(tester, 'Review'), _ink);
  });
}
