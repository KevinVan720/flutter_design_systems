import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

import 'support/stint.dart';

/// A page that scrolls is drawn as one picture, whatever stands in its rows. A fade that keeps a layer where nothing is faded cuts it into as many
/// pictures as it has rows, and each of them is drawn again in every frame.
void main() {
  setUpAll(loadFaces);

  for (final place in Place.tabs) {
    testWidgets('Nothing on the page of ${place.name} keeps a layer for a fade that does not show', (tester) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final launch = StintLaunch(place: place, appearance: Appearance.light);
      await tester.pumpWidget(stintPlain(launch, launch.createRepository()..latency = Duration.zero));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      final idle = <String>[];
      var lists = 0;
      void walk(Layer layer) {
        if (layer is OpacityLayer && layer.alpha == 255) idle.add('${layer.debugCreator}'.split(' ← ').take(6).join(' ← '));
        if (layer is ContainerLayer) {
          for (var child = layer.firstChild; child != null; child = child.nextSibling) {
            walk(child);
          }
        }
      }

      for (final page in find.byType(Scrollable).evaluate()) {
        final inside = page.findRenderObject();
        if (inside is! RenderBox || !inside.hasSize || inside.size.height < 300) continue;
        // Of the page alone: the bars that float over it are few, whatever its length.
        void look(RenderObject object) {
          if (object is RenderAbstractViewport && object.isRepaintBoundary && object.debugLayer != null) {
            lists++;
            walk(object.debugLayer!);
          } else {
            object.visitChildren(look);
          }
        }

        look(inside);
      }
      expect(lists, greaterThan(0), reason: 'no page that scrolls');
      expect(idle, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });
  }
}
