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

    testWidgets('with the slide shown gone, a screen reader hears which one is '
        'there, loop: $loop', (tester) async {
      count = 5;
      await show(tester, carousel(loop: loop));
      controller.jumpToPage(4);
      await tester.pumpAndSettle();
      tester.takeAnnouncements();
      update(() => count = 2);
      await tester.pumpAndSettle();
      expect(tester.takeAnnouncements().map((a) => a.message), [
        'Slide 2 of 2',
      ]);
      // The one shown is still there, and with none there is none to name.
      for (final n in [4, 0]) {
        update(() => count = n);
        await tester.pumpAndSettle();
        expect(tester.takeAnnouncements(), isEmpty);
      }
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

  testWidgets('in a loop the slide shown stays as others come and go, in every '
      'frame and with its state', (tester) async {
    count = 5;
    await show(
      tester,
      carousel(
        loop: true,
        itemBuilder: (_, i) => _Kept(key: ValueKey(i), slide: i),
      ),
    );
    controller.jumpToPage(1);
    await tester.pumpAndSettle();
    final state = tester.state(find.byKey(const ValueKey(1)));
    for (final n in [3, 7, 2, 4]) {
      update(() => count = n);
      for (var frame = 0; frame < 3; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('Slide 1').hitTestable(), findsOne, reason: '$n');
        expect(controller.position.value, 1, reason: '$n');
      }
      expect(tester.state(find.byKey(const ValueKey(1))), same(state));
    }
    // Turns still find their way, round either end.
    for (final to in [3, 0, 2]) {
      controller.animateToPage(to).ignore();
      await tester.pumpAndSettle();
      expect(find.text('Slide $to').hitTestable(), findsOne);
      expect(controller.page, to);
    }
  });

  testWidgets('in a loop a turn goes on as a slide comes', (tester) async {
    await show(tester, carousel(loop: true));
    controller.animateToPage(1).ignore();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final place = controller.position.value;
    expect(place, inExclusiveRange(0, 1));
    update(() => count = 4);
    await tester.pump(const Duration(milliseconds: 16));
    expect(controller.position.value, inExclusiveRange(place, 1));
    await tester.pumpAndSettle();
    expect(find.text('Slide 1').hitTestable(), findsOne);
    expect(told, [1]);
  });

  testWidgets('in a loop it comes back to its slide after others went', (
    tester,
  ) async {
    count = 5;
    final bucket = PageStorageBucket();
    Widget page() => PageStorage(
      bucket: bucket,
      child: KeyedSubtree(
        key: const PageStorageKey('slides'),
        child: carousel(loop: true),
      ),
    );
    await show(tester, page());
    controller.jumpToPage(1);
    await tester.pumpAndSettle();
    update(() => count = 3);
    await tester.pumpAndSettle();
    expect(find.text('Slide 1').hitTestable(), findsOne);
    await show(tester, const SizedBox());
    await show(tester, page());
    await tester.pumpAndSettle();
    expect(find.text('Slide 1').hitTestable(), findsOne);
  });

  testWidgets(
    'an arrow, Home or End that turns nothing leaves the focus on the '
    'control in the slide',
    (tester) async {
      final nodes = [for (var i = 0; i < 3; i++) FocusNode()];
      for (final node in nodes) {
        addTearDown(node.dispose);
      }
      await show(
        tester,
        carousel(
          itemBuilder: (_, i) =>
              Focus(focusNode: nodes[i], child: Text('Buy $i')),
        ),
      );
      for (final (slide, keys) in [
        (2, [LogicalKeyboardKey.arrowRight, LogicalKeyboardKey.end]),
        (0, [LogicalKeyboardKey.arrowLeft, LogicalKeyboardKey.home]),
      ]) {
        controller.jumpToPage(slide);
        await tester.pumpAndSettle();
        nodes[slide].requestFocus();
        await tester.pump();
        for (final key in keys) {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
          expect(controller.page, slide);
          expect(nodes[slide].hasPrimaryFocus, isTrue, reason: '$key');
        }
      }
      // One that turns takes it along: the control goes with its slide.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(controller.page, 1);
      expect(nodes[1].hasFocus, isFalse);
      expect(
        FocusManager.instance.primaryFocus!.debugLabel,
        'RawCarousel slides',
      );
    },
  );

  for (final still in [false, true]) {
    testWidgets(
      'focusable: false: an arrow gives the focus to the first control '
      'of the next slide, Reduce Motion: $still',
      (tester) async {
        final nodes = [for (var i = 0; i < 4; i++) FocusNode()];
        for (final node in nodes) {
          addTearDown(node.dispose);
        }
        count = 4;
        await tester.pumpWidget(
          harness(
            reduceMotion: still,
            Align(
              alignment: Alignment.topLeft,
              child: carousel(
                focusable: false,
                // The third has none.
                itemBuilder: (_, i) => i == 2
                    ? const Text('Nothing to press')
                    : Column(
                        children: [
                          Focus(focusNode: nodes[i], child: Text('Buy $i')),
                          const Focus(child: Text('More')),
                        ],
                      ),
              ),
            ),
          ),
        );
        nodes[0].requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(controller.page, 1);
        expect(nodes[1].hasPrimaryFocus, isTrue);
        // Over a slide without one the arrows still work.
        for (final page in [2, 3]) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pumpAndSettle();
          expect(controller.page, page);
        }
        expect(nodes[3].hasPrimaryFocus, isTrue);
        // Two at once: the last one's.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pumpAndSettle();
        expect(controller.page, 0);
        expect(nodes[0].hasPrimaryFocus, isTrue);
      },
    );
  }

  testWidgets('without slides it takes no other key', (tester) async {
    final slides = FocusNode(), after = FocusNode();
    addTearDown(slides.dispose);
    addTearDown(after.dispose);
    await show(
      tester,
      Column(
        children: [
          SizedBox(
            width: 400,
            height: 300,
            child: RawCarousel(
              focusNode: slides,
              itemCount: 0,
              itemBuilder: (_, i) => Text('Slide $i'),
            ),
          ),
          Focus(focusNode: after, child: const Text('After')),
        ],
      ),
    );
    slides.requestFocus();
    await tester.pump();
    for (final key in [LogicalKeyboardKey.end, LogicalKeyboardKey.arrowRight]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(slides.hasPrimaryFocus, isTrue);
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(after.hasPrimaryFocus, isTrue);
  });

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

// A slide with a state.
class _Kept extends StatefulWidget {
  const _Kept({super.key, required this.slide});

  final int slide;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  @override
  Widget build(BuildContext context) =>
      Center(child: Text('Slide ${widget.slide}'));
}
