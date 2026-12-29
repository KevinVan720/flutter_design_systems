// The words and the icon a style colours: those of a step, of a wheel, of a large
// title and the arrow of a disclosure.
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperStepProgress(
        steps: const ['Cart', 'Address', 'Review'],
        currentStep: 1,
        style: HyperStyle(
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

  testWidgets('a large title', (tester) async {
    await tester.pumpWidget(
      const HyperApp(
        home: CustomScrollView(
          slivers: [
            HyperSliverAppBar(
              title: Text('Notes'),
              largeTitle: Text('All notes'),
              style: HyperStyle(
                foregroundColor: WidgetStatePropertyAll(_ink),
              ),
            ),
          ],
        ),
      ),
    );
    expect(_colorOf(tester, 'All notes'), _ink);
  });

  testWidgets('the arrow of a disclosure', (tester) async {
    await show(
      tester,
      const HyperDisclosure(
        title: Text('Returns'),
        style: HyperStyle(iconColor: WidgetStatePropertyAll(_ink)),
        child: Text('Within 30 days'),
      ),
    );
    final arrow = tester.widget<HyperIcon>(
      find.byWidgetPredicate(
        (widget) =>
            widget is HyperIcon && widget.icon == HyperIcons.chevronDown,
      ),
    );
    expect(arrow.color, _ink);
  });

  testWidgets('the words of a wheel', (tester) async {
    await show(
      tester,
      HyperWheelPicker(
        columns: [
          HyperWheelColumn(itemCount: 3, itemLabel: (index) => 'Hall $index'),
          HyperWheelColumn(itemCount: 3, itemLabel: (index) => 'Seat $index'),
        ],
        selection: const [0, 0],
        headings: const ['Room', 'Place'],
        separators: const [':'],
        onChanged: (_) {},
        style: const HyperStyle(foregroundColor: WidgetStatePropertyAll(_ink)),
      ),
    );
    for (final words in ['Hall 0', 'Seat 0', 'Room', ':']) {
      expect(_colorOf(tester, words), _ink, reason: words);
    }
  });
}
