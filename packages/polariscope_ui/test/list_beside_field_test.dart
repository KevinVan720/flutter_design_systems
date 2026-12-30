// The list of a combobox stands as far from its field as a select's, under it and
// over it, and the arrow of both stands at one place and turns up while the list
// is open.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/parts/common.dart' show ListArrow;
import 'package:polariscope_ui/src/parts/field.dart' show FieldWindow;

import 'support.dart';

const _words = ['Draft', 'Review', 'Final'];

final _fields = <String, Widget Function()>{
  'a select': () => PolariscopeSelect<String>(
    items: [
      for (final word in _words)
        PolariscopeSelectItem(value: word, label: word),
    ],
    value: _words[1],
    onChanged: (_) {},
  ),
  'a combobox': () => PolariscopeCombobox<String>(
    options: _words,
    value: _words[1],
    onSelected: (_) {},
    displayStringForOption: (word) => word,
  ),
};

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('the arrow of both stands as far in (${direction.name})', (
      tester,
    ) async {
      final insets = <double>[];
      for (final field in _fields.values) {
        await tester.pumpWidget(
          host(
            Directionality(
              textDirection: direction,
              child: SizedBox(width: 280, child: field()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final box = tester.getRect(find.byType(FieldWindow));
        final arrow = tester.getRect(find.byType(ListArrow));
        insets.add(
          direction == TextDirection.ltr
              ? box.right - arrow.right
              : arrow.left - box.left,
        );
      }
      expect(insets.last, moreOrLessEquals(insets.first, epsilon: .01));
    });
  }

  for (final MapEntry(key: name, value: field) in _fields.entries) {
    for (final up in [false, true]) {
      testWidgets("$name's list opens 6 px ${up ? 'over' : 'under'} it", (
        tester,
      ) async {
        await tester.pumpWidget(
          host(
            Align(
              alignment: up ? Alignment.bottomCenter : Alignment.topCenter,
              child: SizedBox(width: 280, child: field()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final box = tester.getRect(find.byType(FieldWindow));
        await tester.tapAt(box.center);
        await tester.pumpAndSettle();
        final list = tester.getRect(find.byType(PolariscopeMenuSurface));
        expect(
          up ? box.top - list.bottom : list.top - box.bottom,
          moreOrLessEquals(6, epsilon: .01),
        );
      });
    }

    testWidgets("$name's arrow turns up while its list is open", (
      tester,
    ) async {
      for (final reduce in [false, true]) {
        await tester.pumpWidget(
          host(SizedBox(width: 280, child: field()), reduce: reduce),
        );
        await tester.pumpAndSettle();
        double turns() => tester
            .widget<RotationTransition>(
              find.descendant(
                of: find.byType(FieldWindow),
                matching: find.byType(RotationTransition),
              ),
            )
            .turns
            .value;
        expect(turns(), 0);
        await tester.tap(find.byType(FieldWindow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 1));
        expect(turns(), reduce ? .5 : lessThan(.5));
        await tester.pumpAndSettle();
        expect(turns(), .5);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }
}
