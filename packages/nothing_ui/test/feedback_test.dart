import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:ui_core/ui_core.dart' show RawMotionMode, RawMotionScope;

import 'support.dart';

void main() {
  buildsEverywhere({
    'A meter': () => const NothingMeter(value: 46, max: 64),
    'An empty meter': () => const NothingMeter(value: 0),
    'A full meter': () => const NothingMeter(value: 1),
    'A skeleton': () => const NothingSkeleton(),
    'A skeleton of a row': () => const Row(
      children: [
        NothingSkeleton.circle(),
        SizedBox(width: 12),
        Expanded(child: NothingSkeleton.text()),
      ],
    ),
  });

  group('A meter', () {
    testWidgets('is red where the reading is wrong', (tester) async {
      await show(
        tester,
        const NothingMeter(value: 0.95, low: 0.3, high: 0.8, optimum: 0.1),
      );
      expect((await colour(tester)).most, greaterThan(60));
    });

    testWidgets('says its reading', (tester) async {
      await show(
        tester,
        const NothingMeter(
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
        const NothingMeter(
          value: 0.5,
          style: NothingStyle(
            minimumSize: WidgetStatePropertyAll(Size(40, 10)),
          ),
        ),
      );
      expect(tester.getSize(find.byType(NothingMeter)).height, 10);
    });
  });

  group('A skeleton', () {
    testWidgets('is grey and says that it loads', (tester) async {
      await show(
        tester,
        const NothingSkeleton(semanticLabel: 'Loading'),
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
        const RawMotionScope(mode: RawMotionMode.off, child: NothingSkeleton()),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('of a line is as high as the words', (tester) async {
      await show(tester, const NothingSkeleton.text(), settle: false);
      final usual = tester.getSize(find.byType(NothingSkeleton)).height;
      await show(tester, const NothingSkeleton.text(), scale: 2, settle: false);
      expect(tester.getSize(find.byType(NothingSkeleton)).height, usual * 2);
    });
  });
}
