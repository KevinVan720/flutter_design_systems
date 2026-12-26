import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawMotionMode, RawMotionScope;

import 'support.dart';

void main() {
  buildsEverywhere({
    'A meter': () => const OneMeter(value: 46, max: 64),
    'An empty meter': () => const OneMeter(value: 0),
    'A full meter': () => const OneMeter(value: 1),
    'A skeleton': () => const OneSkeleton(),
    'A skeleton of a row': () => const Row(
      children: [
        OneSkeleton.circle(),
        SizedBox(width: 12),
        Expanded(child: OneSkeleton.text()),
      ],
    ),
  });

  group('A meter', () {
    testWidgets('says its reading', (tester) async {
      await show(
        tester,
        const OneMeter(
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
        const OneMeter(
          value: 0.5,
          style: OneStyle(minimumSize: WidgetStatePropertyAll(Size(40, 10))),
        ),
      );
      expect(tester.getSize(find.byType(OneMeter)).height, 10);
    });
  });

  group('A skeleton', () {
    testWidgets('stands still for someone who asks for less motion', (
      tester,
    ) async {
      await show(
        tester,
        const RawMotionScope(mode: RawMotionMode.off, child: OneSkeleton()),
      );
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('of a line is as high as the words', (tester) async {
      await show(tester, const OneSkeleton.text(), settle: false);
      final usual = tester.getSize(find.byType(OneSkeleton)).height;
      await show(tester, const OneSkeleton.text(), scale: 2, settle: false);
      expect(tester.getSize(find.byType(OneSkeleton)).height, usual * 2);
    });
  });
}
