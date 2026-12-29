// A date field low on the page opens its calendar over it when it has no room
// under it and has room above. It opened under it, the last weeks out of
// sight.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The panel's own height, and how much of what it holds is out of sight.
  (Rect panel, double hidden) panelOf(WidgetTester tester) {
    final panel = find.byWidgetPredicate(
      (widget) => '${widget.runtimeType}' == 'Fluent2PopoverSurface',
    );
    final scroll = tester.state<ScrollableState>(
      find.descendant(of: panel, matching: find.byType(Scrollable)).first,
    );
    return (tester.getRect(panel), scroll.position.maxScrollExtent);
  }

  Future<void> pump(
    WidgetTester tester, {
    required double top,
    required Widget field,
    Size window = const Size(402, 874),
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Fluent2App(
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, top, 16, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [field],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final date = Fluent2DatePicker(
    semanticLabel: 'Due date',
    value: DateTime(2026, 11, 20),
    onChanged: (_) {},
  );

  for (final (place, top, above) in [
    ('high on the page', 60.0, false),
    ('low on the page', 610.0, true),
  ]) {
    testWidgets('a date field $place', (tester) async {
      await pump(tester, top: top, field: date);
      await tester.tap(find.byType(Fluent2DatePicker));
      await tester.pumpAndSettle();
      final field = tester.getRect(find.byType(Fluent2DatePicker));
      final (panel, hidden) = panelOf(tester);
      expect(hidden, 0, reason: 'the whole month is in sight');
      if (above) {
        expect(panel.bottom, lessThan(field.top));
        expect(panel.bottom, greaterThan(field.top - 8));
      } else {
        expect(panel.top, greaterThan(field.bottom));
        expect(panel.top, lessThan(field.bottom + 8));
      }
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('it stays on its side while the months go by', (tester) async {
    await pump(tester, top: 610, field: date);
    await tester.tap(find.byType(Fluent2DatePicker));
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(Fluent2DatePicker));
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.pumpAndSettle();
      expect(panelOf(tester).$1.bottom, lessThan(field.top));
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('with room on neither side it takes the larger', (tester) async {
    await pump(tester, top: 230, field: date, window: const Size(700, 480));
    await tester.tap(find.byType(Fluent2DatePicker));
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(Fluent2DatePicker));
    final (panel, hidden) = panelOf(tester);
    expect(hidden, greaterThan(0));
    expect(panel.bottom, lessThan(field.top));
    expect(panel.top, greaterThanOrEqualTo(8));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a tap beside the panel closes it', (tester) async {
    await pump(tester, top: 610, field: date);
    await tester.tap(find.byType(Fluent2DatePicker));
    await tester.pumpAndSettle();
    // Over the panel, in its own column.
    await tester.tapAt(Offset(40, panelOf(tester).$1.top - 40));
    await tester.pumpAndSettle();
    expect(find.byType(Fluent2Calendar), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('under a finger on a tablet the whole month is in sight', (
    tester,
  ) async {
    await pump(tester, top: 60, field: date, window: const Size(834, 1112));
    await tester.tap(find.byType(Fluent2DatePicker));
    await tester.pumpAndSettle();
    final (panel, hidden) = panelOf(tester);
    expect(hidden, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
