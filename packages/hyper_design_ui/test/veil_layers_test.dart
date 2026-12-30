import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';

void main() {
  // A page on a picture goes out under its bars into the picture itself, a
  // piece of it that is masked.
  Future<void> show(WidgetTester t) async {
    t.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(402, 780);
    addTearDown(t.view.reset);
    await t.pumpWidget(
      HyperApp(
        home: HyperScaffold(
          destinations: const [
            HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Today'),
            HyperDestination(icon: HyperIcon(HyperIcons.check), label: 'Tasks'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          backdrop: const HyperBackdrop(
            shade: Color(0xFF2A4C80),
            picture: ColoredBox(color: Color(0xFF4070B0)),
          ),
          body: CustomScrollView(
            slivers: [
              const HyperSliverAppBar(title: Text('Today')),
              HyperSliverPage(
                sliver: SliverList.builder(
                  itemCount: 60,
                  itemBuilder: (context, i) =>
                      SizedBox(height: 40, child: Text('$i')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.drag(find.byType(CustomScrollView), const Offset(0, -300));
    await t.pumpAndSettle();
  }

  // Each masked layer with the clip it stands in and the pictures it holds.
  List<(Rect?, Rect, List<Object?>)> masks(WidgetTester t) {
    final found = <(Rect?, Rect, List<Object?>)>[];
    void walk(Layer layer, Rect? cut) {
      if (layer is ShaderMaskLayer) {
        final pictures = <Object?>[];
        void gather(Layer layer) {
          if (layer is PictureLayer) pictures.add(layer.picture);
          if (layer is ContainerLayer) {
            for (var l = layer.firstChild; l != null; l = l.nextSibling) {
              gather(l);
            }
          }
        }

        gather(layer);
        found.add((cut, layer.maskRect!, pictures));
      }
      if (layer is ContainerLayer) {
        final own = layer is ClipRectLayer ? layer.clipRect : null;
        for (var l = layer.firstChild; l != null; l = l.nextSibling) {
          walk(l, own);
        }
      }
    }

    walk(t.binding.renderViews.first.debugLayer!, null);
    return found;
  }

  testWidgets('no mask is larger than the strip it is for', (t) async {
    await show(t);
    final there = masks(t);
    expect(there, hasLength(2), reason: 'at the head and at the foot');
    for (final (cut, mask, _) in there) {
      expect(mask.height, lessThan(200));
      expect(cut, mask);
    }
  });

  testWidgets('a page that scrolls leaves the veil at its foot', (t) async {
    await show(t);
    final before = masks(t).last.$3;
    final page = t.state<ScrollableState>(find.byType(Scrollable).first);
    page.position.jumpTo(page.position.pixels + 40);
    await t.pump();
    expect(masks(t).last.$3, before);
  });
}
