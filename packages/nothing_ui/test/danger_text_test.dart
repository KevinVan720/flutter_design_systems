import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:nothing_ui/nothing_ui.dart';
import 'package:nothing_ui/src/parts/select.dart' show NothingMenuRow;

import 'support.dart';

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

Color _colorOf(WidgetTester tester, String words) =>
    DefaultTextStyle.of(tester.element(find.text(words))).style
        .merge(tester.widget<Text>(find.text(words)).style)
        .color!;

void main() {
  test('red words are read on every ground of the dark', () {
    const c = NothingColors.dark;
    for (final ground in [c.page, c.card, c.panel, c.menu]) {
      expect(_contrast(c.dangerText, ground), greaterThanOrEqualTo(4.5));
    }
    expect(NothingColors.light.dangerText, NothingColors.light.danger);
  });

  test('a red of your own is for the words too', () {
    const own = Color(0xFFFFAA00), words = Color(0xFFFFCC66);
    const c = NothingColors.dark;
    expect(c.copyWith(danger: own).dangerText, own);
    expect(c.copyWith(danger: own, dangerText: words).dangerText, words);
    expect(c.copyWith(dangerText: words).danger, c.danger);
    expect(c.copyWith(page: own).dangerText, c.dangerText);
    expect(c == c.copyWith(dangerText: words), isFalse);
  });

  testWidgets('words in red take it, a face in red does not', (tester) async {
    const c = NothingColors.dark;
    await show(
      tester,
      Column(
        children: [
          const NothingTextField(labelText: 'Name', errorText: 'Too short'),
          NothingButton(
            onPressed: () {},
            isDestructiveAction: true,
            child: const Text('Leave'),
          ),
          NothingButton.soft(
            onPressed: () {},
            isDestructiveAction: true,
            child: const Text('Remove'),
          ),
          NothingButton.primary(
            onPressed: () {},
            isDestructiveAction: true,
            child: const Text('Delete'),
          ),
          const NothingTag(label: Text('Overdue'), tone: NothingTone.danger),
          const NothingBadge(label: '3', tone: NothingTone.danger),
          const NothingMenuRow(label: Text('Erase'), isDestructiveAction: true),
        ],
      ),
    );
    for (final words in ['Too short', 'Leave', 'Overdue', 'Erase']) {
      expect(_colorOf(tester, words), c.dangerText, reason: words);
    }
    expect(
      _contrast(_colorOf(tester, 'Remove'), c.disc),
      greaterThanOrEqualTo(4.5),
    );
    expect(_colorOf(tester, 'Delete'), const Color(0xFFFFFFFF));
    expect(_colorOf(tester, '3'), const Color(0xFFFFFFFF));
    await tester.pumpWidget(const SizedBox());
  });
}
