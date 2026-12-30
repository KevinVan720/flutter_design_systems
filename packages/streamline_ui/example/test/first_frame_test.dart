// The program that draws a recess's shade comes with an app's first frame, and
// a part painted before it is painted once more: as the ring it was, it would
// be blurred anew for every frame it is in.
import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:streamline_ui/src/material/ink.dart';
import 'package:streamline_ui/streamline_ui.dart';

void main() {
  testWidgets('no ring is blurred after the first frame', (tester) async {
    final calls = _Calls();
    await tester.pumpWidget(
      StreamlineApp(
        home: StreamlinePaint(
          size: const Size(180, 40),
          painter: _Recess(calls),
        ),
      ),
    );
    await tester.pump();
    expect(calls.blurred.last, isFalse);
    // And no more than that.
    final painted = calls.blurred.length;
    await tester.pump();
    await tester.pump();
    expect(calls.blurred, hasLength(painted));
  });
}

class _Recess extends CustomPainter {
  const _Recess(this.calls);

  final _Calls calls;

  @override
  void paint(Canvas canvas, Size size) {
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(8),
    );
    calls.recess(
      box,
      box.shift(const Offset(0, 2)),
      2,
      const Color(0x99000000),
    );
  }

  @override
  bool shouldRepaint(_Recess old) => false;
}

/// Notes of each shape drawn whether its paint blurs it.
class _Calls implements Canvas {
  final List<bool> blurred = [];

  @override
  dynamic noSuchMethod(Invocation call) {
    for (final paint in call.positionalArguments.whereType<Paint>()) {
      blurred.add(paint.maskFilter != null);
    }
    return null;
  }
}
