/// Tests a design system runs on its action sheet: with more rows than a phone
/// has room for it stands under the status bar and scrolls, and its last row
/// and its Cancel keep clear of the home bar.
///
/// ```dart
/// testActionSheet(
///   app: (home) => PlannerApp(home: home),
///   open: (context, rows) => showPlannerActionSheet(
///     context: context,
///     title: const Text('Move to'),
///     actions: [
///       for (final row in rows) PlannerSheetAction(row, onPressed: () {}),
///     ],
///   ),
/// );
/// ```
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that the design system's action sheet keeps clear of a phone's bars
/// with more actions than fit, in text of 100 % and 200 %.
///
/// [app] makes the design system's app with a home. [open] opens its action
/// sheet from a context in that home, with a title and an action for each of
/// the rows.
///
/// The words on the sheet stand under the status bar, and a tap up there falls
/// on the page behind and closes it. A finger scrolls the rows to the last one,
/// which then stands whole over the home bar and over [cancel], the words of
/// the button that closes the sheet. Both take a tap. Null where the sheet has
/// no such button.
void testActionSheet({
  required Widget Function(Widget home) app,
  required void Function(BuildContext context, List<String> rows) open,
  String? cancel = 'Cancel',
}) => _testRows(
  'an action sheet',
  app: (rows) => app(const SizedBox.expand(key: _page)),
  // The sheet's own future, over when it closes, is not waited for.
  open: (tester, rows) async {
    open(tester.element(find.byKey(_page)), rows);
  },
  cancel: cancel,
);

/// Tests the same of a menu or a select whose rows come up as a sheet on a
/// phone.
///
/// [control] makes the control with a choice for each of the rows; a tap in its
/// middle opens the sheet.
///
/// ```dart
/// testMenuSheet(
///   app: (home) => PlannerApp(home: home),
///   control: (rows) => PlannerSelect(options: rows, onChanged: (_) {}),
/// );
/// ```
void testMenuSheet({
  required Widget Function(Widget home) app,
  required Widget Function(List<String> rows) control,
  String? cancel,
}) => _testRows(
  'a menu that comes up as a sheet',
  app: (rows) => app(
    Center(
      child: KeyedSubtree(key: _control, child: control(rows)),
    ),
  ),
  open: (tester, rows) => tester.tap(find.byKey(_control)),
  cancel: cancel,
);

void _testRows(
  String name, {
  required Widget Function(List<String> rows) app,
  required Future<void> Function(WidgetTester tester, List<String> rows) open,
  required String? cancel,
}) {
  final rows = [for (var i = 1; i <= 40; i++) 'Place $i'];

  for (final scale in [1.0, 2.0]) {
    testWidgets('$name with forty rows keeps clear of a phone\'s bars, in text '
        'of ${(scale * 100).round()} %', (tester) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = _window
        ..padding = const FakeViewPadding(top: _top, bottom: _home)
        ..viewPadding = const FakeViewPadding(top: _top, bottom: _home);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(rows));
      await tester.pumpAndSettle();

      Future<void> show() async {
        await open(tester, rows);
        await tester.pumpAndSettle();
        expect(
          _pressable(tester, rows.first),
          isNotEmpty,
          reason: 'The first row is out of reach.',
        );
      }

      Future<void> toEnd() async {
        for (var i = 0; i < 40; i++) {
          if (_pressable(tester, rows.last).isNotEmpty) break;
          await tester.dragFrom(_middle, const Offset(0, -300));
          await tester.pumpAndSettle();
        }
        // To the very end, where the last row may still be half hidden.
        await tester.dragFrom(_middle, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(
          _pressable(tester, rows.last),
          isNotEmpty,
          reason: 'The last row is out of reach.',
        );
      }

      void isClosed() => expect(
        find.semantics.byLabel(RegExp('Place \\d+')),
        findsNothing,
        reason: 'The sheet is still there.',
      );

      await show();
      for (final element in find.byType(RichText).evaluate()) {
        final words = (element.widget as RichText).text.toPlainText().trim();
        final drawn = find.byElementPredicate((other) => other == element);
        if (words.isEmpty || drawn.hitTestable().evaluate().isEmpty) continue;
        expect(
          tester.getRect(drawn).top,
          greaterThanOrEqualTo(_top - _slack),
          reason: '"$words" stands under the status bar.',
        );
      }
      await tester.tapAt(Offset(_window.width / 2, _top - 6));
      await tester.pumpAndSettle();
      isClosed();

      await show();
      await toEnd();
      final last = _pressable(tester, rows.last).last;
      expect(
        last.bottom,
        lessThanOrEqualTo(_window.height - _home + _slack),
        reason: 'The last row stands on the home bar.',
      );
      if (cancel != null) {
        final button = _pressable(tester, cancel);
        expect(button, isNotEmpty, reason: '$cancel is out of reach.');
        final place = button.last;
        expect(
          place.bottom,
          lessThanOrEqualTo(_window.height - _home + _slack),
          reason: '$cancel stands on the home bar.',
        );
        if (place.top > last.top) {
          expect(
            last.bottom,
            lessThanOrEqualTo(place.top + _slack),
            reason: '$cancel covers the last row.',
          );
        }
        await tester.tapAt(place.center);
        await tester.pumpAndSettle();
        isClosed();
        await show();
        await toEnd();
      }
      await tester.tapAt(_pressable(tester, rows.last).last.center);
      await tester.pumpAndSettle();
      isClosed();
    });
  }
}

// Where a finger presses the row or the button that a screen reader calls
// [words], however they are written.
List<Rect> _pressable(WidgetTester tester, String words) {
  final said = RegExp('\\b${RegExp.escape(words)}\\b', caseSensitive: false);
  return [
    for (final element in find.bySemanticsLabel(said).evaluate())
      if (element.renderObject case final RenderBox box)
        if (box.localToGlobal(Offset.zero) & box.size case final place
            when tester
                .hitTestOnBinding(place.center)
                .path
                .any((hit) => _presses(hit.target, box)))
          place,
  ];
}

// Whether [target] is [box], a part of it, or no more than the press area round
// it: a list or a sheet that holds it is hit where the row is out of sight too.
bool _presses(Object target, RenderBox box) =>
    target is RenderBox &&
    (_holds(box, target) ||
        _holds(target, box) && target.size.height < box.size.height + 48);

bool _holds(RenderObject outer, RenderObject inner) {
  for (RenderObject? at = inner; at != null; at = at.parent) {
    if (identical(at, outer)) return true;
  }
  return false;
}

const _page = ValueKey<String>('ui_core_test page');
const _control = ValueKey<String>('ui_core_test control');
const _window = Size(402, 874);
const _middle = Offset(201, 480);
const double _home = 34;
const double _top = 62;
const double _slack = .5;
