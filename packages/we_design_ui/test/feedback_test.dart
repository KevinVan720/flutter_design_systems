import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawMotionMode, RawMotionScope;

import 'support.dart';

void main() {
  buildsEverywhere({
    'A meter': () => const WeMeter(value: 46, max: 64),
    'An empty meter': () => const WeMeter(value: 0),
    'A full meter': () => const WeMeter(value: 1),
    'A skeleton': () => const WeSkeleton(),
    'A skeleton of a row': () => const Row(
      children: [
        WeSkeleton.avatar(),
        SizedBox(width: 12),
        Expanded(child: WeSkeleton.text()),
      ],
    ),
  });

  group('A meter', () {
    testWidgets('is red where the reading is wrong', (tester) async {
      await show(
        tester,
        const WeMeter(value: 0.95, low: 0.3, high: 0.8, optimum: 0.1),
      );
      expect((await colour(tester)).most, greaterThan(60));
    });

    testWidgets('says its reading', (tester) async {
      await show(
        tester,
        const WeMeter(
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
        const WeMeter(
          value: 0.5,
          style: WeStyle(minimumSize: WidgetStatePropertyAll(Size(40, 10))),
        ),
      );
      expect(tester.getSize(find.byType(WeMeter)).height, 10);
    });
  });

  group('A skeleton', () {
    testWidgets('is grey and says that it loads', (tester) async {
      await show(
        tester,
        const WeSkeleton(semanticLabel: 'Loading'),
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
        const RawMotionScope(mode: RawMotionMode.off, child: WeSkeleton()),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('of a line is as high as the words', (tester) async {
      await show(tester, const WeSkeleton.text(), settle: false);
      final usual = tester.getSize(find.byType(WeSkeleton)).height;
      await show(tester, const WeSkeleton.text(), scale: 2, settle: false);
      expect(tester.getSize(find.byType(WeSkeleton)).height, usual * 2);
    });
  });
}
