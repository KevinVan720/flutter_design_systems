// A wide window: a page stays as wide as its content is easy to read, in the
// middle of the room beside the list of places, and its buttons at its sides.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_one_design/stint_one_design.dart';

const _pages = {
  'today': OnePage.cards,
  'tasks': OnePage.cards,
  'detail': OnePage.forms,
  'comments': OnePage.forms,
  'projects': OnePage.cards,
  'project': OnePage.forms,
  // The switch stands where the list of projects has it, and the team under it.
  'team': double.infinity,
  'time': OnePage.cards,
  'report': OnePage.cards,
  'settings': OnePage.forms,
};

void main() {
  for (final width in [1440.0, 1920.0, 2560.0]) {
    for (final MapEntry(key: name, value: most) in _pages.entries) {
      testWidgets('$name at ${width.round()}', (tester) async {
        await _open(tester, name, width);
        final pages = tester.widgetList<OnePage>(find.byType(OnePage));
        expect(pages, isNotEmpty);
        // The page that was asked for is the last one, beside its list.
        expect(pages.last.maxWidth, most);
        for (var i = 0; i < pages.length; i++) {
          _keepsToItsColumn(tester, find.byType(OnePage).at(i));
        }
        await _close(tester);
      }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
    }

    testWidgets('the pages of Settings at ${width.round()}', (tester) async {
      await _open(tester, 'settings', width);
      for (final row in ['Weekly target', 'Commands', 'About Stint']) {
        await tester.tap(find.text(row).first);
        await _wait(tester);
        expect(
          tester.widgetList<OnePage>(find.byType(OnePage)).last.maxWidth,
          OnePage.forms,
        );
        _keepsToItsColumn(tester, find.byType(OnePage).last);
      }
      await _close(tester);
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));

    testWidgets('the assistant at ${width.round()}', (tester) async {
      await _open(tester, 'assistant', width);
      final page = tester.getRect(find.byType(AssistantPage));
      _within(
        tester,
        find.byType(AssistantPage),
        page,
        AssistantPage.maxWidth + 40,
      );
      await _close(tester);
    }, variant: const TargetPlatformVariant({TargetPlatform.macOS}));
  }
}

Future<void> _open(WidgetTester tester, String page, double width) async {
  tester.view
    ..physicalSize = Size(width, 1000)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    StintOneDesign(launch: StintLaunch.fromUri(Uri.parse('/?page=$page'))),
  );
  await _wait(tester);
}

Future<void> _wait(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

void _keepsToItsColumn(WidgetTester tester, Finder page) {
  final most = tester.widget<OnePage>(page).maxWidth;
  final room = tester.getRect(page);
  _within(tester, page, room, most);
  if (room.width < most + 40) return;
  // What is on it takes the whole column, and the buttons keep to its sides.
  final edge = room.center.dx + most / 2;
  final cards = find.descendant(
    of: page,
    matching: find.byWidgetPredicate(
      (w) =>
          w is OneCard ||
          w is OneListGroup ||
          w is OneTabBar ||
          w is OneAccordion,
    ),
  );
  if (cards.evaluate().isNotEmpty) {
    final right = [
      for (final e in cards.evaluate())
        _place(e.renderObject! as RenderBox).right,
    ].reduce((a, b) => a > b ? a : b);
    expect(right, closeTo(edge, 1));
  }
  final buttons = find.descendant(
    of: find.descendant(of: page, matching: find.byType(OneAppBar)),
    matching: find.byType(OneIconButton),
  );
  for (final e in buttons.evaluate()) {
    expect(_place(e.renderObject! as RenderBox).right, lessThan(edge + 8));
  }
  if (buttons.evaluate().isNotEmpty) {
    expect(
      _place(buttons.evaluate().last.renderObject! as RenderBox).right,
      closeTo(edge, 8),
    );
  }
}

// Every word and every card of [page] stands in the middle [most] of [room].
void _within(WidgetTester tester, Finder page, Rect room, double most) {
  final left = room.center.dx - most / 2 - 1,
      right = room.center.dx + most / 2 + 1;
  final seen = find.descendant(
    of: page,
    matching: find.byWidgetPredicate(
      (w) =>
          w is RichText ||
          w is OneCard ||
          w is OneListGroup ||
          w is OneTextField,
    ),
  );
  for (final e in seen.evaluate()) {
    final box = e.renderObject! as RenderBox;
    if (!box.hasSize || box.size.isEmpty) continue;
    final at = _drawn(box);
    if (room.width <= most) continue;
    final words = box is RenderParagraph
        ? box.text.toPlainText()
        : '${e.widget.runtimeType}';
    expect(at.left, greaterThanOrEqualTo(left), reason: words);
    expect(at.right, lessThanOrEqualTo(right), reason: words);
  }
}

// Where [box] draws: words in the middle of a wide box are where they stand.
Rect _drawn(RenderBox box) {
  final place = _place(box);
  if (box is! RenderParagraph) return place;
  final words = box.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: box.text.toPlainText().length),
  );
  if (words.isEmpty) return place;
  return words
      .map((word) => word.toRect())
      .reduce((a, b) => a.expandToInclude(b))
      .shift(place.topLeft);
}

Rect _place(RenderBox box) => box.localToGlobal(Offset.zero) & box.size;
