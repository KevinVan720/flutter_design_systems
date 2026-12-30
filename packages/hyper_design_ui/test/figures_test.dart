// Figures in the look's own typeface: equally wide where they stand under each
// other or run, and an hour that stands at its colon.
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() {
  testWidgets('fixed-width figures have one width at every weight', (
    tester,
  ) async {
    final type = HyperThemeData.dark().textTheme;
    for (final style in [type.display, type.body, type.title]) {
      final fixed = style.copyWith(
        fontFeatures: const [FontFeature.tabularFigures()],
      );
      final widths = [
        for (var figure = 0; figure < 10; figure++) _width('$figure', fixed),
      ];
      for (final width in widths) {
        expect(width, moreOrLessEquals(widths.first, epsilon: 0.01));
      }
      // The typeface's own 1 is narrower: these are really the fixed ones.
      expect(
        _width('1', style.copyWith(fontFeatures: const [])),
        lessThan(widths[1]),
      );
    }
  });

  for (final platform in [TargetPlatform.macOS, TargetPlatform.iOS]) {
    testWidgets('an hour begins where a field\'s words do on '
        '${platform.name}', (tester) async {
      final text = TextEditingController(text: 'Words');
      addTearDown(text.dispose);
      Future<(Rect, Rect)> shown(int hour) async {
        await tester.pumpWidget(
          HyperApp(
            home: Center(
              child: SizedBox(
                width: 300,
                child: Column(
                  children: [
                    HyperTextField(controller: text),
                    HyperTimeField(
                      value: HyperTimeOfDay(hour: hour, minute: 15),
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        return (
          tester.getRect(find.text(hour > 12 ? '${hour - 12}' : '$hour')),
          tester.getRect(find.text(':')),
        );
      }

      final (two, _) = await shown(12);
      final words = tester.getRect(find.byType(EditableText));
      expect(two.left, moreOrLessEquals(words.left, epsilon: 2));
      final (one, colon) = await shown(9);
      expect(one.left, moreOrLessEquals(words.left, epsilon: 2));
      expect(colon.left - one.right, lessThan(4));
      final minutes = tester.getRect(find.text('15'));
      expect(minutes.left - colon.right, lessThan(4));
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(platform));
  }

  testWidgets('from right to left an hour stands at its colon too', (
    tester,
  ) async {
    final text = TextEditingController(text: 'Words');
    addTearDown(text.dispose);
    await tester.pumpWidget(
      HyperApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: SizedBox(
              width: 300,
              child: Column(
                children: [
                  HyperTextField(controller: text),
                  HyperTimeField(
                    value: const HyperTimeOfDay(hour: 9, minute: 15),
                    onChanged: (_) {},
                  ),
                  HyperDateField(
                    value: DateTime(2026, 11, 12),
                    onChanged: (_) {},
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final hour = tester.getRect(find.text('9'));
    final colon = tester.getRect(find.text(':'));
    expect(colon.left, greaterThanOrEqualTo(hour.right));
    expect(colon.left - hour.right, lessThan(4));
    // The figures at the edge stand where a field's words do.
    final words = tester
        .state<EditableTextState>(find.byType(EditableText).first)
        .renderEditable;
    final edge = words
        .getBoxesForSelection(
          const TextSelection(baseOffset: 0, extentOffset: 5),
        )
        .last
        .right;
    for (final last in ['15', '2026']) {
      expect(
        tester.getRect(find.text(last)).right,
        moreOrLessEquals(words.localToGlobal(Offset(edge, 0)).dx, epsilon: 1),
        reason: last,
      );
    }
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}

double _width(String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
