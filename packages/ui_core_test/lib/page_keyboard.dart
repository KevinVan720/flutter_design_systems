/// Tests a design system runs on its page: what stands at the foot of a page
/// stands over a phone's keyboard, with a tab bar under the page and without.
///
/// ```dart
/// testPageKeyboard(
///   app: (home) => PlannerApp(home: home),
///   page: (body) => PlannerPage(body: body),
///   overTabBar: (body) => PlannerShell(body: PlannerPage(body: body)),
///   field: const PlannerField(labelText: 'Comment'),
/// );
/// ```
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that a page of the design system makes room for a phone's keyboard,
/// once: over a tab bar the keyboard covers the bar too.
///
/// [app] makes the design system's app with a home. [page] makes a page round a
/// body, with no bar under it, and [overTabBar] the same over the design
/// system's tab bar. The body is a list with [field], one of the design
/// system's text fields, under it: the page does not scroll by itself.
///
/// [footerPage] makes a page that scrolls round a long form, with a footer:
/// the footer stands over the keyboard, and the line being typed on is whole
/// over the footer. Null where the page takes no footer.
///
/// The field and the footer may end up to [clearance] over the keyboard, their
/// own margin. While the keyboard comes up and goes the field keeps the focus
/// and the text.
void testPageKeyboard({
  required Widget Function(Widget home) app,
  required Widget Function(Widget body) page,
  required Widget Function(Widget body) overTabBar,
  required Widget field,
  Widget Function(Widget body, Widget footer)? footerPage,
  double clearance = 48,
}) {
  for (final (name, make) in [
    ('a page', page),
    ('a page over a tab bar', overTabBar),
  ]) {
    testWidgets('a field at the foot of $name stands over the keyboard', (
      tester,
    ) async {
      await _show(
        tester,
        app(
          make(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [for (var i = 0; i < 40; i++) Text('Row $i')],
                  ),
                ),
                KeyedSubtree(key: _field, child: field),
              ],
            ),
          ),
        ),
      );
      final line = find.descendant(
        of: find.byKey(_field),
        matching: find.byType(EditableText),
      );
      await tester.enterText(line, 'Half a line');
      await tester.pumpAndSettle();
      final rest = tester.getRect(find.byKey(_field));
      final focus = FocusManager.instance.primaryFocus;

      for (final height in _rise) {
        await _raise(tester, height);
        expect(
          tester.getRect(find.byKey(_field)).bottom,
          lessThanOrEqualTo(_window.height - height + _slack),
          reason: 'A keyboard $height high covers the field.',
        );
      }
      await tester.pumpAndSettle();
      final up = tester.getRect(find.byKey(_field));
      expect(
        up.bottom,
        greaterThanOrEqualTo(_window.height - _keyboard - clearance),
        reason: 'The page makes more room than the keyboard takes.',
      );
      expect(up.height, moreOrLessEquals(rest.height, epsilon: _slack));
      expect(
        FocusManager.instance.primaryFocus,
        same(focus),
        reason: 'The field loses the focus as the keyboard comes up.',
      );
      expect(tester.widget<EditableText>(line).controller.text, 'Half a line');

      await _raise(tester, 0);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.byKey(_field)), rest);
    });
  }

  if (footerPage == null) return;
  testWidgets("a page's footer stands over the keyboard, and the line typed "
      'on over the footer', (tester) async {
    await _show(
      tester,
      app(
        footerPage(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < 40; i++)
                SizedBox(height: 40, child: Text('$i')),
              KeyedSubtree(key: _field, child: field),
            ],
          ),
          const SizedBox(key: _footer, height: 40, child: Text('Save')),
        ),
      ),
    );
    final line = find.descendant(
      of: find.byKey(_field, skipOffstage: false),
      matching: find.byType(EditableText, skipOffstage: false),
      skipOffstage: false,
    );
    await tester.ensureVisible(line);
    await tester.pumpAndSettle();
    await tester.showKeyboard(line);
    for (final height in _rise) {
      await _raise(tester, height);
    }
    await tester.pumpAndSettle();
    final edge = _window.height - _keyboard;
    final foot = tester.getRect(find.byKey(_footer));
    expect(foot.bottom, inInclusiveRange(edge - clearance, edge + _slack));
    expect(
      tester.getRect(line).bottom,
      lessThanOrEqualTo(foot.top + _slack),
      reason: 'The footer covers the line being typed on.',
    );
  });
}

const _field = ValueKey<String>('ui_core_test field');
const _footer = ValueKey<String>('ui_core_test footer');
const _window = Size(402, 874);
const double _home = 34;
const double _top = 62;
const double _keyboard = 328;
const double _slack = .5;

// The keyboard on its way up, as an iPhone tells it.
const List<double> _rise = [20, 90, 200, 300, _keyboard];

Future<void> _show(WidgetTester tester, Widget app) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = _window
    ..padding = const FakeViewPadding(top: _top, bottom: _home)
    ..viewPadding = const FakeViewPadding(top: _top, bottom: _home);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

// One frame with a keyboard [height] high: what it covers of the home
// indicator's room is no padding any more.
Future<void> _raise(WidgetTester tester, double height) async {
  tester.view
    ..viewInsets = FakeViewPadding(bottom: height)
    ..padding = FakeViewPadding(top: _top, bottom: math.max(0, _home - height));
  await tester.pump();
}
