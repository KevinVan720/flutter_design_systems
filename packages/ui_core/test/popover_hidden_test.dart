// A popover or a menu whose button is kept but not shown: another tab in front
// of its page, or a Visibility that maintains its state. Nothing moves there,
// so the surface can't play its way out; it goes at once.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late ValueNotifier<bool> shown;
  late MenuController menu;
  late int beside;

  setUp(() {
    shown = ValueNotifier(true);
    menu = MenuController();
    beside = 0;
  });
  tearDown(() => shown.dispose());

  Widget page({bool consumes = false, WidgetBuilder? inside}) => harness(
    Column(
      children: [
        GestureDetector(onTap: () => beside++, child: const Text('beside')),
        ValueListenableBuilder(
          valueListenable: shown,
          builder: (context, isShown, child) =>
              Visibility(visible: isShown, maintainState: true, child: child!),
          child: RawPopover(
            controller: menu,
            consumeOutsideTaps: consumes,
            anchorBuilder: (context, anchor) => RawButton(
              onPressed: anchor.toggle,
              builder: (context, states, _) => const Text('button'),
            ),
            overlayBuilder: (context, info) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RawButton(
                  onPressed: () {
                    info.close();
                    shown.value = false;
                  },
                  builder: (context, states, _) => const Text('go away'),
                ),
                ?inside?.call(context),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('button'));
    await tester.pumpAndSettle();
    expect(find.text('go away'), findsOne);
  }

  Future<void> expectGone(WidgetTester tester) async {
    await tester.pumpAndSettle();
    expect(find.text('go away'), findsNothing);
    expect(menu.isOpen, isFalse);
    await tester.tap(find.text('beside'));
    expect(beside, 1, reason: 'the page has its taps');
    // Shown again, the button opens it as ever.
    shown.value = true;
    await tester.pumpAndSettle();
    expect(find.text('go away'), findsNothing);
    await open(tester);
  }

  for (final consumes in [false, true]) {
    final named = consumes ? ', where it takes the tap that closes it' : '';

    testWidgets('it goes as its own item hides its button$named', (
      tester,
    ) async {
      await tester.pumpWidget(page(consumes: consumes));
      await open(tester);
      await tester.tap(find.text('go away'));
      await expectGone(tester);
    });

    testWidgets('it goes as its button is hidden part way through its '
        'close$named', (tester) async {
      await tester.pumpWidget(page(consumes: consumes));
      await open(tester);
      menu.close();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(find.text('go away'), findsOne);
      shown.value = false;
      await expectGone(tester);
    });

    testWidgets('open, it goes as the app hides its button$named', (
      tester,
    ) async {
      await tester.pumpWidget(page(consumes: consumes));
      await open(tester);
      shown.value = false;
      await expectGone(tester);
    });
  }

  testWidgets('a page that something in it opened over its button leaves it '
      'open', (tester) async {
    late BuildContext surface;
    await tester.pumpWidget(
      page(
        inside: (_) => Builder(
          builder: (context) {
            surface = context;
            return const Text('pick');
          },
        ),
      ),
    );
    await open(tester);
    final navigator = Navigator.of(surface);
    unawaited(
      RawPopover.stayOpenWhile(
        surface,
        navigator.push(
          PageRouteBuilder<void>(
            pageBuilder: (context, _, _) => const Text('picker'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('picker'), findsOne);
    expect(menu.isOpen, isTrue);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text('go away'), findsOne);
  });
}
