// What a minute of the parts that run on makes: a browser keeps each different
// gradient until the page is closed (RawGradient).
import 'dart:ui' show FragmentProgram;

import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  late final FragmentProgram program;
  setUpAll(() async {
    program = await FragmentProgram.fromAsset(
      'packages/ui_core/shaders/gradient.frag',
    );
  });
  setUp(() => RawGradient.debugUse(program));
  tearDown(() => RawGradient.debugUse(null));

  for (final brightness in Brightness.values) {
    testWidgets('a minute of what runs on, ${brightness.name}', (tester) async {
      final now = ValueNotifier(Duration.zero);
      addTearDown(now.dispose);
      await tester.pumpWidget(
        OneApp(
          brightness: brightness,
          home: Align(
            child: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  const OneProgressBar(value: null),
                  const OneProgressRing(value: .4),
                  const OneSpinner(),
                  const OneSkeleton(),
                  const OneWorkMark(state: RawWorkState.working),
                  const OneWorkMark(state: RawWorkState.needsYou),
                  ValueListenableBuilder(
                    valueListenable: now,
                    builder: (context, at, _) => OneSoundBars(
                      levels: const [.4, .8, .6, .3, .9, .5],
                      position: at,
                      duration: const Duration(minutes: 1),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      const frame = Duration(microseconds: 16667);
      for (var i = 0; i < 3600; i++) {
        now.value += frame;
        await tester.pump(frame);
      }
      debugPrint('${brightness.name}: ${RawGradient.debugCount}');
      expect(RawGradient.debugCount, inInclusiveRange(1, 400));
    });
  }
}
