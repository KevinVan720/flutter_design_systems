// DesignFontFamilyCheck: an app's own font families reach the text as the app
// names them.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';

import 'behaviour_harness.dart';

const _check = DesignFontFamilyCheck(
  label: 'Test',
  families: ['Inter', 'packages/my_fonts/Lora'],
);

// A screen whose own words name the two families, over a design system's
// [base].
Widget _screen(TextStyle base) => harness(
  DefaultTextStyle(
    style: base,
    child: const Column(
      children: [
        Text('Oat loaf', style: TextStyle(fontFamily: 'Inter')),
        Text(
          'Rye loaf',
          style: TextStyle(fontFamilyFallback: ['Lora'], package: 'my_fonts'),
        ),
      ],
    ),
  ),
);

void main() {
  testWidgets('a base style with a package puts it before an app family', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(const TextStyle(fontFamily: 'Mine', package: 'my_design')),
    );
    final report = await tester.runDesignCheck(_check);
    expect(report.problems, [
      'the text "Oat loaf" is set in packages/my_design/Inter, not in Inter: '
          'a text style under it was made with package:, which stays before '
          "another style's family; name the registered family there and leave "
          'package out',
    ]);
  });

  testWidgets('a base style that names its registered family keeps them', (
    tester,
  ) async {
    await tester.pumpWidget(
      _screen(const TextStyle(fontFamily: 'packages/my_design/Mine')),
    );
    expect(await tester.runDesignCheck(_check), hasNoDesignProblems);
  });

  testWidgets('typed text is read', (tester) async {
    final typed = TextEditingController(text: 'Rye');
    final node = FocusNode();
    addTearDown(typed.dispose);
    addTearDown(node.dispose);
    await tester.pumpWidget(
      harness(
        EditableText(
          controller: typed,
          focusNode: node,
          style: const TextStyle(
            fontFamily: 'Mine',
            package: 'my_design',
          ).merge(const TextStyle(fontFamily: 'Inter')),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF000000),
        ),
      ),
    );
    final report = await tester.runDesignCheck(
      const DesignFontFamilyCheck(families: ['Inter']),
    );
    expect(report.problems.single, startsWith('the text "Rye" is set in '));
  });

  testWidgets('a family that no text names is a problem', (tester) async {
    await tester.pumpWidget(harness(const Text('Oat loaf')));
    final report = await tester.runDesignCheck(_check);
    expect(report.problems, [
      'no text on the screen is set in Inter',
      'no text on the screen is set in packages/my_fonts/Lora',
    ]);
  });
}
