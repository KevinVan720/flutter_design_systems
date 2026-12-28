// The bands move as a page scrolls, and every piece hears of it: one a list holds
// but has not laid out yet, too. It has no size to ask for.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

import 'support.dart';

class _Unlaid extends SingleChildRenderObjectWidget {
  const _Unlaid({required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderUnlaid();
}

class _RenderUnlaid extends RenderBox
    with RenderObjectWithChildMixin<RenderBox> {
  @override
  void performLayout() => size = constraints.smallest;

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {}
}

void main() {
  testWidgets('a page scrolls over a piece without a size', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      host(
        ListView(
          controller: controller,
          children: const [
            PolariscopeCard(child: SizedBox(height: 900)),
            _Unlaid(child: PolariscopeCard(child: SizedBox(height: 90))),
            PolariscopeCard(child: SizedBox(height: 900)),
          ],
        ),
      ),
    );
    await tester.pump();
    controller.jumpTo(400);
    expect(tester.takeException(), isNull);
    await tester.pump();
    controller.jumpTo(420);
    expect(tester.takeException(), isNull);
  });
}
