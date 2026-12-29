// A tab bar that is taken away before it was ever laid out: a page that is built
// for one window and gone in the next. It made its controller as it went, where
// the theme can't be read any more, and that was an error.
import 'package:civic_ui/civic_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds its child, but never lays it out.
class _NotYet extends SingleChildRenderObjectWidget {
  const _NotYet({required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderNotYet();
}

class _RenderNotYet extends RenderProxyBox {
  @override
  void performLayout() => size = constraints.smallest;

  @override
  void paint(PaintingContext context, Offset offset) {}

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {}
}

void main() {
  testWidgets('it goes without an error', (tester) async {
    Widget app(Widget child) => CivicApp(home: Center(child: child));
    await tester.pumpWidget(
      app(
        _NotYet(
          child: CivicTabBar(
            tabs: const [
              CivicTab(label: Text('Details')),
              CivicTab(label: Text('Documents')),
            ],
            selectedIndex: 0,
            onTap: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpWidget(app(const SizedBox()));
    expect(tester.takeException(), isNull);
  });
}
