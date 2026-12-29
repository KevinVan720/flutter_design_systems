import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';
import 'package:ui_core/ui_core.dart' show RawMotionMode, RawMotionScope;

import 'support.dart';

void main() {
  loadTheLight();

  buildsEverywhere({
    'A meter': () => const BacklitMeter(value: 46, max: 64),
    'An empty meter': () => const BacklitMeter(value: 0),
    'A full meter': () => const BacklitMeter(value: 1),
    'A skeleton': () => const BacklitSkeleton(),
    'A skeleton of a row': () => const Row(
      children: [
        BacklitSkeleton.circle(),
        SizedBox(width: 12),
        Expanded(child: BacklitSkeleton.text()),
      ],
    ),
  });

  group('A meter', () {
    testWidgets('is full of light up to its value', (tester) async {
      await show(tester, const BacklitMeter(value: 0.5));
      final full = await colour(tester);
      expect(full.most, greaterThan(60));
      expect(full.at, lessThan(0.5));
      await show(
        tester,
        const BacklitMeter(value: 0.5),
        direction: TextDirection.rtl,
      );
      expect((await colour(tester)).at, greaterThan(0.5));
      await show(
        tester,
        const BacklitMeter(value: 0.8),
        theme: BacklitThemeData.light(effects: BacklitEffects.plain),
      );
      expect((await colour(tester)).most, lessThan(12));
    });

    testWidgets('is red where the reading is wrong', (tester) async {
      await show(
        tester,
        const BacklitMeter(value: 0.95, low: 0.3, high: 0.8, optimum: 0.1),
        theme: BacklitThemeData.dark(effects: BacklitEffects.plain),
      );
      expect((await colour(tester)).most, greaterThan(60));
    });

    testWidgets('says its reading', (tester) async {
      await show(
        tester,
        const BacklitMeter(
          value: 46,
          max: 64,
          semanticLabel: 'Storage',
          semanticValue: '46 of 64 GB',
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Storage')),
        isSemantics(value: '46 of 64 GB'),
      );
    });

    testWidgets('is as high as its style says', (tester) async {
      await show(
        tester,
        const BacklitMeter(
          value: 0.5,
          style: BacklitStyle(
            minimumSize: WidgetStatePropertyAll(Size(40, 10)),
          ),
        ),
      );
      expect(tester.getSize(find.byType(BacklitMeter)).height, 10);
    });
  });

  group('A skeleton', () {
    testWidgets('has a faint light at most and says that it loads', (
      tester,
    ) async {
      await show(
        tester,
        const BacklitSkeleton(semanticLabel: 'Loading'),
        settle: false,
      );
      // All of a wave, wherever the clock of all skeletons stands. A lit meter
      // has over 60.
      for (var i = 0; i < 24; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect((await colour(tester)).most, lessThan(30));
      }
      expect(find.bySemanticsLabel('Loading'), findsOne);
    });

    testWidgets('stands still for someone who asks for less motion', (
      tester,
    ) async {
      await show(
        tester,
        const RawMotionScope(mode: RawMotionMode.off, child: BacklitSkeleton()),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('of a line is as high as the words', (tester) async {
      await show(tester, const BacklitSkeleton.text(), settle: false);
      final usual = tester.getSize(find.byType(BacklitSkeleton)).height;
      await show(tester, const BacklitSkeleton.text(), scale: 2, settle: false);
      expect(tester.getSize(find.byType(BacklitSkeleton)).height, usual * 2);
    });
  });
}
