// An app under a RawGradientHost begins as it shows, however long the shader takes. Run
// it with `flutter test --platform chrome test/gradient_host_test.dart`.
@TestOn('browser')
library;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/src/internal/gradient_wait.dart';
import 'package:ui_core/ui_core.dart';

/// Fades in as soon as it is built.
class _Opening extends StatefulWidget {
  const _Opening();

  @override
  State<_Opening> createState() => _OpeningState();
}

class _OpeningState extends State<_Opening>
    with SingleTickerProviderStateMixin {
  late final AnimationController fade = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..forward();

  @override
  void dispose() {
    fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: fade, child: const SizedBox.expand());
}

class _Piece extends CustomPainter {
  _Piece(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_Piece old) => false;
}

void main() {
  testWidgets('a widget test finds the app at once', (tester) async {
    var saved = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RawGradientHost(
          child: Center(
            child: GestureDetector(
              onTap: () => saved++,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RawLinearGradient(
                    colors: [Color(0xFF204060), Color(0xFF6080A0)],
                  ),
                ),
                child: Text('Save'),
              ),
            ),
          ),
        ),
      ),
    );
    expect(tester.binding.sendFramesToEngine, isTrue);
    await tester.tap(find.text('Save'));
    expect(saved, 1);
  });

  testWidgets('the app begins as it shows', (tester) async {
    gradientHostWaits = true;
    addTearDown(() => gradientHostWaits = false);
    var painted = 0;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RawGradientHost(
          child: RawDrawAhead(
            enabled: true,
            pieces: [(_) => CustomPaint(painter: _Piece(() => painted++))],
            // Built with the layout, as whatever is in a list.
            child: LayoutBuilder(builder: (_, _) => const _Opening()),
          ),
        ),
      ),
    );
    // The shader is on its way.
    const frame = Duration(milliseconds: 16);
    for (var i = 0; i < 100; i++) {
      await tester.pump(frame);
    }
    expect(tester.binding.sendFramesToEngine, isFalse);

    await tester.runAsync(() async {
      for (var i = 0; i < 100 && !tester.binding.sendFramesToEngine; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    for (var i = 0; i < 100 && !tester.binding.sendFramesToEngine; i++) {
      await tester.pump(frame);
    }
    await tester.pump(frame);
    await tester.pump(frame);
    final opening = tester.state<_OpeningState>(find.byType(_Opening));
    expect(opening.fade.value, lessThan(.1));

    for (var i = 0; i < 20; i++) {
      await tester.pump(frame);
    }
    expect(painted, greaterThan(0), reason: 'the piece drawn ahead');
    expect(opening.fade.value, inInclusiveRange(.2, .5));
    await tester.pumpAndSettle();
  });
}
