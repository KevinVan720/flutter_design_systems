// What a field holds stays on one line: where it has no room beside its name,
// the name stands over it.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:we_design_ui/we_design_ui.dart';

import 'support.dart';

final _first = DateTime(2020), _last = DateTime(2032);
final _day = DateTime(2026, 6, 18);

Widget _range(DateTime end) => WeDateRangePicker(
  labelText: 'Leave',
  value: WeDateRange(start: _day, end: end),
  currentDate: _day,
  firstDate: _first,
  lastDate: _last,
  onChanged: (_) {},
);

// How many lines the words found stand on.
int _lines(WidgetTester tester, Finder words) => {
  for (final paragraph in tester.renderObjectList<RenderParagraph>(
    find.descendant(of: words, matching: find.byType(RichText)),
  ))
    for (final box in paragraph.getBoxesForSelection(
      TextSelection(
        baseOffset: 0,
        extentOffset: paragraph.text.toPlainText().length,
      ),
    ))
      paragraph.localToGlobal(box.toRect().center).dy.round(),
}.length;

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a span of days that fits stands beside its name, '
        '${direction.name}', (tester) async {
      await show(tester, _range(DateTime(2026, 6, 19)), direction: direction);
      final name = tester.getRect(find.text('Leave'));
      final days = tester.getRect(find.textContaining('–'));
      expect(days.center.dy, moreOrLessEquals(name.center.dy, epsilon: 1));
      expect(
        direction == TextDirection.ltr
            ? days.left - name.right
            : name.left - days.right,
        greaterThan(0),
      );
    });

    testWidgets('one that does not stands under it, ${direction.name}', (
      tester,
    ) async {
      await show(
        tester,
        _range(DateTime(2027, 11, 19)),
        width: 320,
        direction: direction,
      );
      final name = tester.getRect(find.text('Leave'));
      final days = find.textContaining('–');
      expect(_lines(tester, find.byType(WeDateRangePicker)), 2);
      expect(tester.getRect(days).top, greaterThanOrEqualTo(name.bottom));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a word of a name is never broken', (tester) async {
    for (var scale = 1.0; scale < 1.3; scale += .02) {
      await show(
        tester,
        WeSelect<int>(
          labelText: 'Estimación',
          items: const [WeSelectItem(value: 1, label: '1 h')],
          value: 1,
          onChanged: (_) {},
        ),
        scale: scale,
      );
      expect(_lines(tester, find.text('Estimación')), 1, reason: '$scale');
    }
  });

  testWidgets('the parts of a day and of a time stay together', (tester) async {
    for (final width in const [280.0, 320.0, 360.0]) {
      for (final (field, parts) in [
        (
          WeDateField(labelText: 'Born', value: _day, onChanged: (_) {}),
          const ['6', '18', '2026'],
        ),
        (
          WeTimeField(
            labelText: 'Starts',
            value: const WeTimeOfDay(hour: 9, minute: 15),
            onChanged: (_) {},
          ),
          const ['9', '15', 'AM'],
        ),
      ]) {
        await show(tester, field, width: width);
        expect(
          {for (final part in parts) tester.getCenter(find.text(part)).dy},
          hasLength(1),
          reason: '$parts at $width',
        );
      }
    }
  });

  testWidgets('a badge of one figure is at least as wide as high', (
    tester,
  ) async {
    for (final scale in const [1.0, 1.5, 2.0, 3.0]) {
      await show(tester, const WeBadge(label: '3'), scale: scale);
      final size = tester.getSize(find.byType(WeBadge));
      expect(size.width, greaterThanOrEqualTo(size.height), reason: '$scale');
      expect(size.width, lessThan(size.height + 4), reason: '$scale');
    }
  });
}
