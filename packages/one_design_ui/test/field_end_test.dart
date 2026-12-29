import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:one_design_ui/src/parts/text_field.dart' show OneFieldLine;
import 'package:one_design_ui/src/parts/time_wheels.dart';

import 'support.dart';

void _any(Object? value) {}

final Map<String, Widget Function(OneStyle? style)> _fields = {
  'time field': (style) => OneTimeField(
    labelText: 'From',
    value: const OneTimeOfDay(hour: 9, minute: 30),
    onChanged: _any,
    style: style,
  ),
  'date field': (style) => OneDateField(
    labelText: 'Day',
    value: DateTime(2027, 3, 4),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: _any,
    style: style,
  ),
  'date picker': (style) => OneDatePicker(
    labelText: 'Due',
    value: DateTime(2027, 3, 4),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: _any,
    style: style,
  ),
  'select': (style) => OneSelect<String>(
    labelText: 'Project',
    value: 'a',
    items: const [OneSelectItem(value: 'a', label: 'Atlas')],
    onChanged: _any,
    style: style,
  ),
  'password field': (style) =>
      OnePasswordField(labelText: 'Password', style: style),
  'number field': (style) => OneNumberField(
    labelText: 'Hours',
    value: 2,
    onChanged: _any,
    style: style,
  ),
};

void main() {
  for (final MapEntry(key: name, value: build) in _fields.entries) {
    testWidgets(
      'the sign at the end of a $name ends where the field does',
      (tester) async {
        for (final direction in TextDirection.values) {
          final ltr = direction == TextDirection.ltr;
          for (final (style, inset) in [
            (null, 0.0),
            (
              const OneStyle(
                side: WidgetStatePropertyAll(
                  BorderSide(color: Color(0xFF000000)),
                ),
              ),
              12.0,
            ),
          ]) {
            await show(tester, build(style), width: 300, direction: direction);
            final field = tester.getRect(find.byType(OneFieldLine));
            final signs = [
              for (final sign in find.byType(OneIcon).evaluate())
                tester.getRect(find.byWidget(sign.widget)),
            ];
            expect(
              ltr
                  ? field.right -
                        signs
                            .map((s) => s.right)
                            .reduce((a, b) => a > b ? a : b)
                  : signs.map((s) => s.left).reduce((a, b) => a < b ? a : b) -
                        field.left,
              moreOrLessEquals(inset, epsilon: 0.01),
              reason: '$direction, $inset',
            );
          }
        }
        await clear(tester);
      },
      variant: const TargetPlatformVariant({
        TargetPlatform.android,
        TargetPlatform.macOS,
      }),
    );
  }

  testWidgets('it does so in large text', (tester) async {
    for (final scale in [1.3, 2.0]) {
      await show(
        tester,
        _fields['time field']!(null),
        width: 300,
        scale: scale,
      );
      expect(
        tester.getRect(find.byType(OneIcon)).right,
        moreOrLessEquals(
          tester.getRect(find.byType(OneFieldLine)).right,
          epsilon: 0.01,
        ),
        reason: '$scale',
      );
    }
    await clear(tester);
  });

  testWidgets('a finger reaches the clock of a time field', (tester) async {
    await show(tester, _fields['time field']!(null), width: 300);
    final field = tester.getRect(find.byType(OneFieldLine));
    expect(find.byType(OneTimeWheels), findsNothing);
    await tester.tapAt(Offset(field.right - 40, field.center.dy));
    await wait(tester);
    expect(find.byType(OneTimeWheels), findsOneWidget);
    await clear(tester);
  });
}
