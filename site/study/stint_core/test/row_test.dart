import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  for (final direction in TextDirection.values) {
    group('A row and the control on its end, ${direction.name}', () {
      late Set<WidgetState> row, control;
      late List<String> presses;

      Future<void> show(WidgetTester tester, {double past = 0}) async {
        row = {};
        control = {};
        presses = [];
        Widget part(
          String name,
          Size size,
          void Function(Set<WidgetState> states) states,
        ) => RawButton(
          semanticLabel: name,
          onPressed: () => presses.add(name),
          builder: (_, now, _) {
            states(now);
            return SizedBox.fromSize(size: size);
          },
        );
        await tester.pumpWidget(
          Directionality(
            textDirection: direction,
            child: Align(
              alignment: Alignment.topLeft,
              child: StintRoom(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  width: 300,
                  child: StintRow(
                    past: past,
                    reach: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 1,
                    ),
                    row: part('Row', const Size(0, 32), (now) => row = now),
                    control: part(
                      'Menu',
                      const Size.square(40),
                      (now) => control = now,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }

      Finder named(String name) => find.byWidgetPredicate(
        (widget) => widget is RawButton && widget.semanticLabel == name,
      );

      testWidgets('The row runs past the list, the control ends on its edge', (
        tester,
      ) async {
        await show(tester);
        expect(
          tester.getRect(named('Row')),
          const Rect.fromLTWH(8, 19, 324, 42),
        );
        expect(
          tester.getRect(named('Menu')),
          Rect.fromLTWH(direction == TextDirection.ltr ? 280 : 20, 20, 40, 40),
        );
      });

      testWidgets('A control may run past the edge, and hears a press there', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await show(tester, past: 9);
        final menu = tester.getRect(find.bySemanticsLabel('Menu'));
        final ltr = direction == TextDirection.ltr;
        expect(ltr ? menu.right : menu.left, ltr ? 320 + 9 : 20 - 9);
        for (final beyond in [-2.0, 2.0, 8.0]) {
          await tester.tapAt(
            Offset(ltr ? 320 + beyond : 20 - beyond, menu.center.dy),
          );
        }
        expect(presses, ['Menu', 'Menu', 'Menu']);
        handle.dispose();
      });

      testWidgets('A pointer on the control rests on the row too', (
        tester,
      ) async {
        await show(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(named('Row')));
        await tester.pump();
        expect(row, contains(WidgetState.hovered));
        expect(control, isNot(contains(WidgetState.hovered)));
        await mouse.moveTo(tester.getCenter(named('Menu')));
        await tester.pump();
        expect(row, contains(WidgetState.hovered));
        expect(control, contains(WidgetState.hovered));
        await mouse.moveTo(const Offset(200, 200));
        await tester.pump();
        expect(row, isNot(contains(WidgetState.hovered)));
        expect(control, isNot(contains(WidgetState.hovered)));
      });

      testWidgets('A press on the control is not the row\'s', (tester) async {
        await show(tester);
        final finger = await tester.startGesture(
          tester.getCenter(named('Menu')),
        );
        await tester.pump(kPressTimeout);
        expect(control, contains(WidgetState.pressed));
        expect(row, isNot(contains(WidgetState.pressed)));
        await finger.up();
        await tester.pumpAndSettle();
        expect(presses, ['Menu']);
        await tester.tap(named('Row'));
        await tester.pumpAndSettle();
        expect(presses, ['Menu', 'Row']);
      });

      testWidgets('A screen reader hears the row, then the control', (
        tester,
      ) async {
        await show(tester);
        expect(
          tester.semantics.simulatedAccessibilityTraversal().map(
            (node) => node.label,
          ),
          ['Row', 'Menu'],
        );
        expect(
          tester
              .getSemantics(named('Row'))
              .getSemanticsData()
              .hasAction(SemanticsAction.tap),
          isTrue,
        );
      });
    });
  }

  testWidgets('A row\'s menu shows its dots alone until it is reached', (
    tester,
  ) async {
    final menu = Completer<void>();
    var opened = 0;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        home: Center(
          child: StintRowMenu(
            open: (_) {
              opened++;
              return menu.future;
            },
            builder: (_, isOpen, open) => StintRowDots(
              open: isOpen,
              dots: const SizedBox(key: ValueKey('dots')),
              child: RawButton(
                semanticLabel: 'Menu',
                onPressed: open,
                builder: (_, _, _) => const SizedBox.square(dimension: 40),
              ),
            ),
          ),
        ),
      ),
    );
    double shown(Finder part) => tester
        .widget<FadeTransition>(
          find.ancestor(of: part, matching: find.byType(FadeTransition)).first,
        )
        .opacity
        .value;
    final button = find.byType(RawButton),
        dots = find.byKey(const ValueKey('dots'));
    void expectFace(bool face) {
      expect(shown(button), face ? 1 : 0);
      expect(shown(dots), face ? 0 : 1);
    }

    expectFace(false);
    expect(find.bySemanticsLabel('Menu'), findsOneWidget);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(button));
    await tester.pumpAndSettle();
    expectFace(true);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expectFace(false);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(opened, 1);
    expectFace(true);
    menu.complete();
    await tester.pumpAndSettle();
    expectFace(false);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expectFace(true);
  });

  testWidgets('A pointer on a list\'s grip rests on the row it moves', (
    tester,
  ) async {
    var row = <WidgetState>{};
    double? kept;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 300,
            child: StintGripList(
              builder: (item) => Row(
                children: [
                  Expanded(
                    child: item((beside) {
                      kept = beside;
                      return StintRow(
                        reach: EdgeInsetsDirectional.only(end: beside),
                        row: RawButton(
                          semanticLabel: 'Row',
                          onPressed: () {},
                          builder: (context, states, child) {
                            row = {...states};
                            return const SizedBox(height: 40);
                          },
                        ),
                      );
                    }),
                  ),
                  const SizedBox(
                    key: ValueKey('grip'),
                    width: 24,
                    height: 24,
                    child: ColoredBox(color: Color(0xFF000000)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(kept, 24);
    expect(tester.getRect(find.byType(RawButton)).right, 300);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(
      location: tester.getCenter(find.byKey(const ValueKey('grip'))),
    );
    await tester.pump();
    expect(row, contains(WidgetState.hovered));
    await mouse.moveTo(const Offset(200, 200));
    await tester.pump();
    expect(row, isNot(contains(WidgetState.hovered)));
  });
}
