import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

// Counts how often it is painted, and is again as [changes] says.
class _Counts extends CustomPainter {
  _Counts(this.changes) : super(repaint: changes);

  final ValueNotifier<int> changes;
  int painted = 0;

  @override
  void paint(Canvas canvas, Size size) => painted++;

  @override
  bool shouldRepaint(_Counts old) => false;
}

void main() {
  testWidgets('a page and what stands at its foot are painted apart', (
    t,
  ) async {
    final page = _Counts(ValueNotifier(0)), foot = _Counts(ValueNotifier(0));
    addTearDown(page.changes.dispose);
    addTearDown(foot.changes.dispose);
    await t.pumpWidget(
      OneApp(
        home: OneScreen.custom(
          foot: CustomPaint(painter: foot, size: const Size(200, 52)),
          child: CustomPaint(painter: page, child: const SizedBox.expand()),
        ),
      ),
    );
    await t.pumpAndSettle();
    final (p, f) = (page.painted, foot.painted);
    foot.changes.value++;
    await t.pump();
    expect((page.painted, foot.painted), (p, f + 1));
    page.changes.value++;
    await t.pump();
    expect((page.painted, foot.painted), (p + 1, f + 1));
  });
}
