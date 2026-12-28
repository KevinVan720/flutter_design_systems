// A carousel whose slides change under it: while a finger holds it, as the
// app turns it, with something in a slide that has the focus.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late RawCarouselController controller;
  late List<int> told;
  late int count;
  late StateSetter update;

  Widget carousel({
    bool loop = false,
    bool focusable = true,
    RawMotion? motion,
    IndexedWidgetBuilder? itemBuilder,
  }) => StatefulBuilder(
    builder: (context, setState) {
      update = setState;
      return SizedBox(
        width: 400,
        height: 300,
        child: RawCarousel(
          controller: controller,
          loop: loop,
          focusable: focusable,
          motion:
              motion ??
              const RawMotion.timed(
                duration: Duration(milliseconds: 350),
                curve: Curves.easeInOutCubic,
              ),
          onPageChanged: told.add,
          itemCount: count,
          itemBuilder: itemBuilder ?? (_, i) => Center(child: Text('Slide $i')),
        ),
      );
    },
  );

  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    harness(Align(alignment: Alignment.topLeft, child: child)),
  );

  setUp(() {
    controller = RawCarouselController();
    told = [];
    count = 3;
  });
  tearDown(() => controller.dispose());

  for (final loop in [false, true]) {
    testWidgets('it turns to a slide just added, loop: $loop', (tester) async {
      await show(tester, carousel(loop: loop));
      update(() => count = 4);
      controller.animateToPage(3).ignore();
      await tester.pumpAndSettle();
      expect(find.text('Slide 3').hitTestable(), findsOne);
      expect((controller.page, told.last), (3, 3));
      update(() => count = 6);
      controller.jumpToPage(5);
      await tester.pumpAndSettle();
      expect(find.text('Slide 5').hitTestable(), findsOne);
      // One that never comes: the last.
      controller.jumpToPage(9);
      await tester.pumpAndSettle();
      expect(controller.page, 5);
    });

    testWidgets('a slide added ends no swipe, loop: $loop', (tester) async {
      await show(tester, carousel(loop: loop));
      final finger = await tester.startGesture(const Offset(300, 150));
      await finger.moveBy(const Offset(-30, 0));
      await finger.moveBy(const Offset(-110, 0));
      await tester.pump();
      final place = controller.position.value;
      expect(place, greaterThan(0.2));
      update(() => count = 4);
      await tester.pump();
      await tester.pump();
      expect(controller.position.value, moreOrLessEquals(place, epsilon: 0.01));
      await finger.moveBy(const Offset(-110, 0));
      await tester.pump();
      expect(controller.position.value, greaterThan(place));
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.text('Slide 1').hitTestable(), findsOne);
      expect(controller.page, 1);
      expect(told, [1]);
    });

    testWidgets('with fewer slides the app hears where it is, loop: $loop', (
      tester,
    ) async {
      count = 5;
      await show(tester, carousel(loop: loop));
      controller.jumpToPage(4);
      await tester.pumpAndSettle();
      told.clear();
      update(() => count = 2);
      await tester.pumpAndSettle();
      expect(find.text('Slide 1').hitTestable(), findsOne);
      expect(controller.page, 1);
      expect(told, [1]);
      // The one shown is still there: nothing to hear.
      update(() => count = 3);
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      expect(told, [1]);
    });

    testWidgets('one slide left while a finger is on it, loop: $loop', (
      tester,
    ) async {
      await show(tester, carousel(loop: loop));
      final finger = await tester.startGesture(const Offset(300, 150));
      await finger.moveBy(const Offset(-30, 0));
      await finger.moveBy(const Offset(-30, 0));
      await tester.pump();
      update(() => count = 1);
      await tester.pump();
      expect(tester.takeException(), isNull);
      await finger.up();
      await tester.pumpAndSettle();
      expect(find.text('Slide 0').hitTestable(), findsOne);
      expect(controller.page, 0);
    });
  }

  testWidgets('on a spring it turns to a slide just added', (tester) async {
    for (final waits in [false, true]) {
      count = 3;
      await show(
        tester,
        carousel(
          motion: const RawMotion.spring(dampingRatio: 1, stiffness: 400),
        ),
      );
      controller.jumpToPage(0);
      await tester.pumpAndSettle();
      update(() => count = 4);
      if (waits) await tester.pumpAndSettle();
      controller.animateToPage(3).ignore();
      await tester.pumpAndSettle();
      expect(find.text('Slide 3').hitTestable(), findsOne, reason: '$waits');
    }
  });

  testWidgets('a text field in a slide keeps its keys', (tester) async {
    final text = TextEditingController(text: 'one');
    final node = FocusNode();
    addTearDown(text.dispose);
    addTearDown(node.dispose);
    await show(
      tester,
      carousel(
        itemBuilder: (_, i) => i > 0
            ? const Text('Next')
            : plainField(controller: text, focusNode: node),
      ),
    );
    await tester.showKeyboard(find.byType(EditableText));
    text.selection = const TextSelection.collapsed(offset: 0);
    for (final (key, place) in [
      (LogicalKeyboardKey.arrowRight, 1),
      (LogicalKeyboardKey.end, 3),
      (LogicalKeyboardKey.arrowRight, 3),
      (LogicalKeyboardKey.home, 0),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect((controller.page, text.selection.baseOffset), (0, place));
    }
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  testWidgets('focusable: false: an arrow from a control in a slide keeps the '
      'focus in the carousel', (tester) async {
    final outside = FocusNode();
    final inside = FocusNode();
    addTearDown(outside.dispose);
    addTearDown(inside.dispose);
    await show(
      tester,
      Column(
        children: [
          Focus(focusNode: outside, child: const Text('Delete all')),
          carousel(
            focusable: false,
            itemBuilder: (_, i) =>
                Focus(focusNode: i == 0 ? inside : null, child: Text('Buy $i')),
          ),
        ],
      ),
    );
    for (final node in [outside, inside]) {
      node.requestFocus();
      await tester.pump();
    }
    for (final page in [1, 2]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect((controller.page, outside.hasFocus), (page, false));
    }
  });
}
