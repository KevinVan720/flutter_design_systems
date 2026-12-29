// A scroll view may tell of a scroll that starts or ends while it is laid out:
// where its end moved under it, and rounding leaves it a hair past the new one,
// it springs back from there; where nothing is left to scroll, it lets go of the
// finger. Nothing may ask for a build then.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  // Heights in tenths: with some of them the end is met exactly, with others not.
  final heights = [for (var tenth = 1; tenth < 20; tenth++) 600 + tenth / 10];

  testWidgets('a scroll area whose content opens at its end', (tester) async {
    for (final height in heights) {
      final scroll = ScrollController(initialScrollOffset: 1e6);
      await tester.pumpWidget(
        harness(
          Center(
            key: ValueKey(height),
            child: SizedBox(
              width: 300,
              height: 400,
              child: RawScrollArea(
                controller: scroll,
                thumbBuilder: (context, thumb) => const SizedBox(),
                child: SingleChildScrollView(
                  controller: scroll,
                  child: SizedBox(height: height),
                ),
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$height high');
      await tester.pumpAndSettle(const Duration(milliseconds: 500));
      expect(scroll.offset, closeTo(height - 400, 0.01));
      await tester.pumpWidget(const SizedBox());
      scroll.dispose();
    }
  });

  testWidgets('a dialog that opens at its end knows it is scrolled', (
    tester,
  ) async {
    for (final height in heights) {
      final scroll = ScrollController(initialScrollOffset: 1e6);
      RawAlertDialogFrameDetails? frame;
      await tester.pumpWidget(
        harness(
          Center(
            key: ValueKey(height),
            child: SizedBox(
              width: 300,
              height: 400,
              child: RawAlertDialog(
                title: 'Changes',
                scrollController: scroll,
                content: SizedBox(height: height),
                actionBuilder: (context, action, details) => Text(action.label),
                frameBuilder: (context, details, child) {
                  frame = details;
                  return child;
                },
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull, reason: '$height high');
      await tester.pumpAndSettle();
      expect(frame!.scrolled, isTrue, reason: '$height high');
      await tester.pumpWidget(const SizedBox());
      scroll.dispose();
    }
  });

  testWidgets('a list that is pulled and has nothing more to scroll lets go of '
      'its indicator', (tester) async {
    RawRefreshIndicatorDetails? state;
    Widget list(int rows) => harness(
      RawRefreshIndicator(
        onRefresh: () async {},
        indicatorBuilder: (context, details) {
          state = details;
          return const SizedBox();
        },
        child: ListView(
          physics: const ClampingScrollPhysics(),
          children: [
            for (var i = 0; i < rows; i++)
              SizedBox(height: 50, child: Text('$i')),
          ],
        ),
      ),
    );
    await tester.pumpWidget(list(30));
    final finger = await tester.startGesture(const Offset(200, 200));
    await finger.moveBy(const Offset(0, 20));
    await finger.moveBy(const Offset(0, 40));
    await tester.pump();
    expect(state!.mode, RawRefreshIndicatorMode.drag);
    await tester.pumpWidget(list(1));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(state!.mode, RawRefreshIndicatorMode.inactive);
    await finger.up();
    await tester.pumpAndSettle();
  });
}
