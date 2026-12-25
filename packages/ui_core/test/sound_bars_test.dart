// Sound as bars: as many as fit, moved through as a slider, coming in while
// it is recorded.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

// The part in a bare app, moving or with Reduce Motion.
Widget _host(Widget child, {bool still = false, TextDirection? direction}) =>
    MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(
        textDirection: direction ?? TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontSize: 10, height: 1),
          child: Center(child: child),
        ),
      ),
    );

void main() {
  late RawSoundBarsDetails details;
  Duration? sought;
  Widget draw(BuildContext context, RawSoundBarsDetails d) {
    details = d;
    return const SizedBox.expand();
  }

  Widget bars({
    Duration at = Duration.zero,
    FocusNode? node,
    TextDirection? direction,
  }) => _host(
    direction: direction,
    SizedBox(
      width: 100,
      child: RawSoundBars(
        levels: const [0, .2, .9, .1, 0, 0, .5, 2],
        position: at,
        duration: const Duration(seconds: 20),
        onSeek: (to) => sought = to,
        barExtent: 25,
        semanticLabel: 'Message',
        builder: draw,
      ),
    ),
  );

  testWidgets('each bar is the loudest of its share', (tester) async {
    await tester.pumpWidget(bars());
    expect(details.bars, [.2, .9, 0, 1]);
    expect(details.played, 0);
    await tester.pumpWidget(bars(at: const Duration(seconds: 10)));
    expect(details.played, closeTo(.5, .01));
  });

  testWidgets('a press moves there, in the reading direction', (tester) async {
    await tester.pumpWidget(bars());
    final box = tester.getRect(find.byType(RawSoundBars));
    await tester.tapAt(box.centerLeft + const Offset(25, 0));
    expect(sought!.inSeconds, closeTo(5, 1));
    await tester.pumpWidget(bars(direction: TextDirection.rtl));
    await tester.tapAt(box.centerLeft + const Offset(25, 0));
    expect(sought!.inSeconds, closeTo(15, 1));
  });

  testWidgets('an arrow is a second; the time is said', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(bars(at: const Duration(seconds: 4)));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Message')),
      isSemantics(value: '0:04 of 0:20', isSlider: true),
    );
    FocusManager.instance.rootScope.descendants
        .firstWhere((node) => node.canRequestFocus && !node.skipTraversal)
        .requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    expect(sought, const Duration(seconds: 5));
    handle.dispose();
  });

  testWidgets('while recording a bar comes in ten times a second', (
    tester,
  ) async {
    Widget recording({bool still = false}) => _host(
      still: still,
      SizedBox(
        width: 100,
        child: RawSoundBars.recording(level: .6, barExtent: 10, builder: draw),
      ),
    );
    await tester.pumpWidget(recording());
    await tester.pump();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(details.bars, hasLength(10));
    expect(details.bars.where((b) => b == .6).length, inInclusiveRange(2, 3));
    expect(details.bars.last, .6);
    await tester.pumpWidget(recording(still: true));
    await tester.pump(const Duration(milliseconds: 130));
    expect(details.shift, 0);
    await tester.pumpWidget(const SizedBox());
  });
}
