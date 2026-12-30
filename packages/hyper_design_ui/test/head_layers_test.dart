import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';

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
  testWidgets('what changes on a page\'s head leaves the page as it was', (
    t,
  ) async {
    final page = _Counts(ValueNotifier(0)), head = _Counts(ValueNotifier(0));
    addTearDown(page.changes.dispose);
    addTearDown(head.changes.dispose);
    await t.pumpWidget(
      HyperApp(
        home: CustomScrollView(
          slivers: [
            HyperSliverAppBar(
              title: const Text('Today'),
              actions: [
                CustomPaint(painter: head, size: const Size.square(40)),
              ],
            ),
            SliverToBoxAdapter(
              child: CustomPaint(painter: page, size: const Size(100, 1500)),
            ),
          ],
        ),
      ),
    );
    await t.pumpAndSettle();
    final (p, h) = (page.painted, head.painted);
    head.changes.value++;
    await t.pump();
    expect((page.painted, head.painted), (p, h + 1));
    // And the page that scrolls under it leaves the head.
    t
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(300);
    await t.pumpAndSettle();
    final scrolled = head.painted;
    t
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position
        .jumpTo(320);
    await t.pump();
    expect(head.painted, scrolled);
  });
}
