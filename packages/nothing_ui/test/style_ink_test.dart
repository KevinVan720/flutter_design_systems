// The words and the icon a style colours: those of a step, of a wheel, of a large
// title and the arrow of a disclosure.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingStepProgress(
        steps: const ['Cart', 'Address', 'Review'],
        currentStep: 1,
        style: NothingStyle(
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
