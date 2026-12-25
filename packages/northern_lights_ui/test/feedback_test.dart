import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:northern_lights_ui/src/parts/meter.dart';
import 'package:northern_lights_ui/src/parts/skeleton.dart';
import 'package:ui_core/ui_core.dart' show RawMotionMode, RawMotionScope;

import 'support.dart';

void main() {
  loadTheLight();

  buildsEverywhere({
    'A meter': () => const AuroraMeter(value: 46, max: 64),
    'An empty meter': () => const AuroraMeter(value: 0),
    'A full meter': () => const AuroraMeter(value: 1),
    'A skeleton': () => const AuroraSkeleton(),
    'A skeleton of a row': () => const Row(
      children: [
        AuroraSkeleton.circle(),
        SizedBox(width: 12),
        Expanded(child: AuroraSkeleton.text()),
      ],
    ),
  });

  group('A meter', () {
    testWidgets('has the light at the end of its value', (tester) async {
      await show(tester, const AuroraMeter(value: 0.8));
      final lit = await colour(tester);
      expect(lit.most, greaterThan(60));
      expect(lit.at, greaterThan(0.5));
      await show(
        tester,
        const AuroraMeter(value: 0.8),
        direction: TextDirection.rtl,
      );
      expect((await colour(tester)).at, lessThan(0.5));
      await show(
        tester,
        const AuroraMeter(value: 0.8),
        theme: AuroraThemeData.light(effects: AuroraEffects.plain),
      );
      expect((await colour(tester)).most, lessThan(12));
    });

    testWidgets('is red where the reading is wrong', (tester) async {
      await show(
        tester,
        const AuroraMeter(value: 0.95, low: 0.3, high: 0.8, optimum: 0.1),
        theme: AuroraThemeData.dark(effects: AuroraEffects.plain),
      );
      expect((await colour(tester)).most, greaterThan(60));
    });

    testWidgets('says its reading', (tester) async {
      await show(
        tester,
        const AuroraMeter(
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
        const AuroraMeter(
          value: 0.5,
          style: AuroraStyle(minimumSize: WidgetStatePropertyAll(Size(40, 10))),
        ),
      );
      expect(tester.getSize(find.byType(AuroraMeter)).height, 10);
    });
  });

  group('A skeleton', () {
    testWidgets('is grey and says that it loads', (tester) async {
      await show(
        tester,
        const AuroraSkeleton(semanticLabel: 'Loading'),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect((await colour(tester)).most, lessThan(12));
      expect(find.bySemanticsLabel('Loading'), findsOne);
    });

    testWidgets('stands still for someone who asks for less motion', (
      tester,
    ) async {
      await show(
        tester,
        const RawMotionScope(mode: RawMotionMode.off, child: AuroraSkeleton()),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('of a line is as high as the words', (tester) async {
      await show(tester, const AuroraSkeleton.text(), settle: false);
      final usual = tester.getSize(find.byType(AuroraSkeleton)).height;
      await show(tester, const AuroraSkeleton.text(), scale: 2, settle: false);
      expect(tester.getSize(find.byType(AuroraSkeleton)).height, usual * 2);
    });
  });
}
