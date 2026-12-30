// The tip that names the search with its keys: in an Arabic sentence they stand as
// anywhere else, the command key left of the letter.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

void main() {
  for (final language in StintLanguage.values) {
    testWidgets('the keys go from left to right, ${language.name}', (
      tester,
    ) async {
      final words = StintWords(language);
      late String tip;
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            tip = stintSearchTip(context, words);
            return const SizedBox();
          },
        ),
      );
      expect(tip, startsWith(words.searchOrAsk));
      expect(tip, endsWith('⌘ K'));
      final line = TextPainter(
        text: TextSpan(text: tip, style: const TextStyle(fontSize: 20)),
        textDirection: words.arabic ? TextDirection.rtl : TextDirection.ltr,
      )..layout();
      addTearDown(line.dispose);
      double leftOf(String sign) {
        final at = tip.lastIndexOf(sign);
        return line
            .getBoxesForSelection(
              TextSelection(baseOffset: at, extentOffset: at + 1),
            )
            .single
            .left;
      }

      expect(leftOf('⌘'), lessThan(leftOf('K')));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a look may write the keys its own way', (tester) async {
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          expect(
            stintSearchTip(
              context,
              const StintWords(),
              keys: 'Cmd K',
              between: '  ',
            ),
            'Search or ask  Cmd K',
          );
          expect(stintShortcut(context, LogicalKeyboardKey.keyK), isNotEmpty);
          return const SizedBox();
        },
      ),
    );
  });
}
