// A disclosure: a header that opens and shuts a region under it, the
// region gone to the keys and a screen reader while shut, the focus moved
// to the header when a shut would strand it; an accordion's single,
// multiple and collapsible policies.
import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

// The bare reference painter: a pressable header and a body that folds
// open on the presence, with a field in it.
Widget _disclosure({
  String title = 'Shipping',
  Object? value,
  bool? expanded,
  bool initiallyExpanded = false,
  ValueChanged<bool>? onExpansionChanged,
  ExpansibleController? controller,
  bool enabled = true,
  String? regionLabel,
  bool heading = false,
  bool maintainState = false,
  RawMotion motion = const RawMotion.spring(dampingRatio: 1, stiffness: 700),
  bool followsReduceMotion = true,
  FocusNode? fieldNode,
  FocusNode? headerNode,
  List<double>? seen,
}) => RawDisclosure(
  value: value,
  expanded: expanded,
  initiallyExpanded: initiallyExpanded,
  onExpansionChanged: onExpansionChanged,
  controller: controller,
  enabled: enabled,
  regionLabel: regionLabel,
  heading: heading,
  maintainState: maintainState,
  motion: motion,
  followsReduceMotion: followsReduceMotion,
  headerBuilder: (context, d) => RawButton(
    focusNode: headerNode,
    onPressed: d.toggle,
    semanticLabel: title,
    excludeSemantics: true,
    builder: (context, states, _) => plainFace(title),
  ),
  bodyBuilder: (context, d) => AnimatedBuilder(
    animation: d.animation,
    builder: (context, child) {
      seen?.add(d.animation.value);
      return ClipRect(
        child: Align(
          alignment: AlignmentDirectional.topStart,
          heightFactor: d.animation.value.clamp(0.0, 1.0),
          child: child,
        ),
      );
    },
    child: SizedBox(
      height: 100,
      child: Column(
        children: [
          Text('$title body'),
          if (fieldNode != null)
            Focus(
              focusNode: fieldNode,
              child: const SizedBox(width: 40, height: 20),
            ),
        ],
      ),
    ),
  ),
);

Finder _body(String title) => find.text('$title body');

// Whether a screen reader finds a node labelled [label].
bool _heard(WidgetTester tester, String label) {
  var found = false;
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().label == label) found = true;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(semanticsOwner().rootSemanticsNode!);
  return found;
}

void main() {
  testWidgets('a press opens it on its spring and shuts it; the body is '
      'gone once shut', (tester) async {
    final told = <bool>[];
    final seen = <double>[];
    await tester.pumpWidget(
      harness(_disclosure(onExpansionChanged: told.add, seen: seen)),
    );
    expect(_body('Shipping'), findsNothing);
    await tester.tap(find.text('Shipping'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(seen.last, greaterThan(0));
    expect(seen.last, lessThan(1));
    await tester.pumpAndSettle();
    expect(seen.last, 1);
    expect(tester.getSize(find.byType(ClipRect)).height, 100);
    await tester.tap(find.text('Shipping'));
    await tester.pumpAndSettle();
    expect(_body('Shipping'), findsNothing);
    expect(told, [true, false]);
  });

  testWidgets('no motion: it opens and shuts at once', (tester) async {
    await tester.pumpWidget(harness(_disclosure(motion: RawMotion.none)));
    await tester.tap(find.text('Shipping'));
    await tester.pump();
    expect(_body('Shipping'), findsOneWidget);
    expect(tester.getSize(find.byType(ClipRect)).height, 100);
    await tester.tap(find.text('Shipping'));
    await tester.pump();
    expect(_body('Shipping'), findsNothing);
  });

  for (final ios in [false, true]) {
    testWidgets(
      'with less motion${ios ? ', as iOS sets it,' : ''} its height is '
      'there at once and what it holds fades in; shut, it is gone at once',
      (tester) async {
        if (ios) iosReduceMotion(tester);
        const slow = RawMotion.spring(dampingRatio: .6, stiffness: 120);
        await tester.pumpWidget(
          harness(
            reduceMotion: !ios,
            RawAccordion<String>(
              multiple: false,
              child: Column(
                children: [
                  _disclosure(value: 'a', motion: slow),
                  _disclosure(title: 'Returns', value: 'b', motion: slow),
                ],
              ),
            ),
          ),
        );
        Iterable<int?> faint() =>
            tester.layers.whereType<OpacityLayer>().map((layer) => layer.alpha);

        Future<void> opens(String title, {required String shut}) async {
          await tester.tap(find.text(title));
          await tester.pump();
          expect(tester.getSize(find.byType(ClipRect)).height, 100);
          expect(_body(title), findsOneWidget);
          expect(_body(shut), findsNothing);
          await tester.pump(const Duration(milliseconds: 40));
          expect(faint(), [inExclusiveRange(20, 250)]);
          await tester.pump(const Duration(milliseconds: 60));
          expect(faint(), isEmpty);
          expect(tester.binding.hasScheduledFrame, isFalse);
        }

        await opens('Shipping', shut: 'Returns');
        await opens('Returns', shut: 'Shipping');
        await tester.tap(find.text('Returns'));
        await tester.pump();
        expect(_body('Returns'), findsNothing);
      },
    );
  }

  for (final follows in [true, false]) {
    for (final ios in [false, true]) {
      testWidgets(
        '${follows ? 'following' : 'not following'} less motion'
        '${ios ? ', as iOS sets it' : ''}, it ${follows ? 'is open at once' : 'opens and shuts as with motion'}',
        (tester) async {
          // Its presence in every frame as it opens and shuts.
          Future<List<double>> run({required bool less}) async {
            if (ios) iosReduceMotion(tester, on: less);
            final seen = <double>[];
            await tester.pumpWidget(const SizedBox());
            await tester.pumpWidget(
              harness(
                reduceMotion: less && !ios,
                _disclosure(followsReduceMotion: follows, seen: seen),
              ),
            );
            for (var i = 0; i < 2; i++) {
              await tester.tap(find.text('Shipping'));
              await tester.pump();
              for (var frame = 0; frame < 40; frame++) {
                await tester.pump(const Duration(milliseconds: 16));
                if (!follows) {
                  expect(tester.layers.whereType<OpacityLayer>(), isEmpty);
                }
              }
            }
            expect(_body('Shipping'), findsNothing);
            return seen;
          }

          final moving = await run(less: false);
          final less = await run(less: true);
          expect(moving.where((at) => at > 0 && at < 1), isNotEmpty);
          expect(less, follows ? everyElement(anyOf(0, 1)) : moving);
        },
      );
    }
  }

  testWidgets('with motion off it opens and shuts at once, whether it follows '
      'less motion or not', (tester) async {
    for (final follows in [true, false]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        harness(
          RawMotionScope(
            mode: RawMotionMode.off,
            child: _disclosure(followsReduceMotion: follows),
          ),
        ),
      );
      await tester.tap(find.text('Shipping'));
      await tester.pump();
      expect(tester.getSize(find.byType(ClipRect)).height, 100);
      expect(tester.layers.whereType<OpacityLayer>(), isEmpty);
      await tester.tap(find.text('Shipping'));
      await tester.pump();
      expect(_body('Shipping'), findsNothing);
    }
  });

  testWidgets('with motion nothing fades in it, and it is no layer', (
    tester,
  ) async {
    await tester.pumpWidget(harness(_disclosure()));
    await tester.tap(find.text('Shipping'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.layers.whereType<OpacityLayer>(), isEmpty);
    }
    expect(_body('Shipping'), findsOneWidget);
  });

  testWidgets('controlled: expanded decides, and a press only tells', (
    tester,
  ) async {
    final told = <bool>[];
    await tester.pumpWidget(
      harness(_disclosure(expanded: false, onExpansionChanged: told.add)),
    );
    await tester.tap(find.text('Shipping'));
    await tester.pumpAndSettle();
    expect(told, [true]);
    expect(_body('Shipping'), findsNothing);
    await tester.pumpWidget(harness(_disclosure(expanded: true)));
    await tester.pumpAndSettle();
    expect(_body('Shipping'), findsOneWidget);
  });

  testWidgets("Flutter's ExpansibleController opens and shuts it", (
    tester,
  ) async {
    final controller = ExpansibleController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(harness(_disclosure(controller: controller)));
    controller.expand();
    await tester.pumpAndSettle();
    expect(_body('Shipping'), findsOneWidget);
    await tester.tap(find.text('Shipping'));
    await tester.pumpAndSettle();
    expect(controller.isExpanded, isFalse);
    expect(_body('Shipping'), findsNothing);
  });

  testWidgets('disabled, its header gets no toggle', (tester) async {
    await tester.pumpWidget(harness(_disclosure(enabled: false)));
    await tester.tap(find.text('Shipping'));
    await tester.pumpAndSettle();
    expect(_body('Shipping'), findsNothing);
  });

  testWidgets('shut while the focus is in its body, the focus goes to its '
      'header, not lost', (tester) async {
    final field = FocusNode(debugLabel: 'field');
    final header = FocusNode(debugLabel: 'header');
    addTearDown(field.dispose);
    addTearDown(header.dispose);
    await tester.pumpWidget(
      harness(
        _disclosure(
          initiallyExpanded: true,
          fieldNode: field,
          headerNode: header,
        ),
      ),
    );
    field.requestFocus();
    await tester.pump();
    expect(field.hasPrimaryFocus, isTrue);
    // A pointer's press on the header leaves the focus in the body.
    await tester.tap(find.text('Shipping'));
    await tester.pump();
    await tester.pump();
    expect(header.hasPrimaryFocus, isTrue);
    await tester.pumpAndSettle();
    expect(header.hasPrimaryFocus, isTrue);
    expect(_body('Shipping'), findsNothing);
  });

  testWidgets('shutting, the body is gone to the keys and a screen reader '
      'at once', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(harness(_disclosure(initiallyExpanded: true)));
    expect(_heard(tester, 'Shipping body'), isTrue);
    await tester.tap(find.text('Shipping'));
    await tester.pump();
    expect(_body('Shipping'), findsOneWidget, reason: 'still folding');
    expect(_heard(tester, 'Shipping body'), isFalse);
    await tester.pumpAndSettle();
    semantics.dispose();
  });

  testWidgets('maintainState keeps a shut body built, offstage', (
    tester,
  ) async {
    await tester.pumpWidget(harness(_disclosure(maintainState: true)));
    expect(find.text('Shipping body', skipOffstage: false), findsOneWidget);
    expect(_body('Shipping'), findsNothing);
  });

  testWidgets("maintainState keeps the body's state through shut and open", (
    tester,
  ) async {
    await tester.pumpWidget(
      harness(
        RawDisclosure(
          maintainState: true,
          initiallyExpanded: true,
          headerBuilder: (context, d) => RawButton(
            onPressed: d.toggle,
            semanticLabel: 'Notes',
            builder: (context, states, _) => plainFace('Notes'),
          ),
          bodyBuilder: (context, d) => const _Kept(),
        ),
      ),
    );
    final before = tester.state<_KeptState>(find.byType(_Kept));
    before.count = 3;
    expect(before.ticking, isTrue);
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    final shut = tester.state<_KeptState>(
      find.byType(_Kept, skipOffstage: false),
    );
    expect(shut, same(before));
    expect(shut.ticking, isFalse);
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    final after = tester.state<_KeptState>(find.byType(_Kept));
    expect(after, same(before));
    expect(after.count, 3);
    expect(after.ticking, isTrue);
  });

  testWidgets('a screen reader hears the header expanded or not, a heading, '
      'and the region it controls, named', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(_disclosure(heading: true, regionLabel: 'Shipping')),
    );
    expect(
      tester.getSemantics(find.text('Shipping')),
      isSemantics(
        label: 'Shipping',
        isButton: true,
        isHeader: true,
        hasExpandedState: true,
        isExpanded: false,
        hasTapAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
    await tester.tap(find.text('Shipping'));
    await tester.pumpAndSettle();
    final header = tester.getSemantics(find.text('Shipping'));
    expect(
      header.getSemanticsData().flagsCollection.isExpanded,
      Tristate.isTrue,
    );
    final controls = header.getSemanticsData().controlsNodes;
    expect(controls, isNotNull);
    expect(controls, hasLength(1));
    SemanticsNode? region;
    void visit(SemanticsNode node) {
      if (node.getSemanticsData().identifier == controls!.single) region = node;
      node.visitChildren((child) {
        visit(child);
        return true;
      });
    }

    visit(semanticsOwner().rootSemanticsNode!);
    expect(region, isNotNull);
    expect(region!.getSemanticsData().role, SemanticsRole.region);
    expect(region!.getSemanticsData().label, 'Shipping');
    semantics.dispose();
  });

  group('RawAccordion', () {
    Widget accordion({
      bool multiple = true,
      bool collapsible = true,
      Set<String>? expanded,
      Set<String> initiallyExpanded = const {},
      ValueChanged<Set<String>>? onExpansionChanged,
    }) => harness(
      RawAccordion<String>(
        multiple: multiple,
        collapsible: collapsible,
        expanded: expanded,
        initiallyExpanded: initiallyExpanded,
        onExpansionChanged: onExpansionChanged,
        child: Column(
          children: [
            _disclosure(title: 'A', value: 'a', motion: RawMotion.none),
            _disclosure(title: 'B', value: 'b', motion: RawMotion.none),
          ],
        ),
      ),
    );

    testWidgets('multiple, the default: each opens on its own', (tester) async {
      final told = <Set<String>>[];
      await tester.pumpWidget(accordion(onExpansionChanged: told.add));
      await tester.tap(find.text('A'));
      await tester.pump();
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(_body('A'), findsOneWidget);
      expect(_body('B'), findsOneWidget);
      expect(told, [
        {'a'},
        {'a', 'b'},
      ]);
    });

    testWidgets('single: opening one shuts the other; collapsible, the open '
        'one shuts', (tester) async {
      await tester.pumpWidget(accordion(multiple: false));
      await tester.tap(find.text('A'));
      await tester.pump();
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(_body('A'), findsNothing);
      expect(_body('B'), findsOneWidget);
      await tester.tap(find.text('B'));
      await tester.pump();
      expect(_body('B'), findsNothing);
    });

    testWidgets('single and not collapsible: the open one stays open', (
      tester,
    ) async {
      final told = <Set<String>>[];
      await tester.pumpWidget(
        accordion(
          multiple: false,
          collapsible: false,
          initiallyExpanded: {'a'},
          onExpansionChanged: told.add,
        ),
      );
      await tester.tap(find.text('A'));
      await tester.pump();
      expect(_body('A'), findsOneWidget);
      expect(told, isEmpty);
    });

    testWidgets('controlled: expanded decides', (tester) async {
      final told = <Set<String>>[];
      await tester.pumpWidget(
        accordion(expanded: {'b'}, onExpansionChanged: told.add),
      );
      expect(_body('B'), findsOneWidget);
      await tester.tap(find.text('A'));
      await tester.pump();
      expect(_body('A'), findsNothing);
      expect(told, [
        {'a', 'b'},
      ]);
    });

    testWidgets('one opening shuts another whose body held the focus: the '
        'focus goes to that one\'s header', (tester) async {
      final field = FocusNode(debugLabel: 'field');
      final headerA = FocusNode(debugLabel: 'A');
      addTearDown(field.dispose);
      addTearDown(headerA.dispose);
      await tester.pumpWidget(
        harness(
          RawAccordion<String>(
            multiple: false,
            initiallyExpanded: const {'a'},
            child: Column(
              children: [
                _disclosure(
                  title: 'A',
                  value: 'a',
                  fieldNode: field,
                  headerNode: headerA,
                ),
                _disclosure(title: 'B', value: 'b'),
              ],
            ),
          ),
        ),
      );
      field.requestFocus();
      await tester.pump();
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(headerA.hasPrimaryFocus, isTrue);
    });
  });
}

// A body with state of its own, and whether its tickers run.
class _Kept extends StatefulWidget {
  const _Kept();

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> {
  int count = 0;
  bool ticking = false;

  @override
  Widget build(BuildContext context) {
    ticking = TickerMode.valuesOf(context).enabled;
    return Text('$count');
  }
}
