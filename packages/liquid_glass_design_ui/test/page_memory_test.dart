import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A page keeps how each layer was drawn, to draw it again for glass. That must not hold the frames before: a page that scrolled kept every one.
void main() {
  SceneBinding.instance;

  testWidgets('a page that moves lets go of the frames before', (t) async {
    await t.runAsync(loadGlass);
    final page = ScrollController();
    addTearDown(page.dispose);
    await t.pumpWidget(
      GlassApp(
        home: Stack(
          children: [
            ListView.builder(
              controller: page,
              itemExtent: 60,
              itemBuilder: (context, i) => Text('Row $i'),
            ),
            const Center(child: Glass(child: SizedBox(width: 120, height: 48))),
          ],
        ),
      ),
    );
    final before = <WeakReference<ui.EngineLayer>>[];
    for (var i = 1; i <= 12; i++) {
      page.jumpTo(i * 7);
      await t.pump(const Duration(milliseconds: 16));
      if (i > 4) continue;
      for (final layer in t.layers.whereType<OffsetLayer>()) {
        // ignore: invalid_use_of_protected_member
        if (layer.engineLayer case final it?) before.add(WeakReference(it));
      }
    }
    expect(before, isNotEmpty);
    int held() => before.where((it) => it.target != null).length;
    // The layers that never changed since are the page's still.
    final still = {
      for (final layer in t.layers.whereType<OffsetLayer>())
        // ignore: invalid_use_of_protected_member
        layer.engineLayer,
    };
    int late() => before
        .where((it) => it.target != null && !still.contains(it.target))
        .length;
    await t.runAsync(() async {
      for (var i = 0; i < 100 && late() > 0; i++) {
        // Room asked for until the memory is cleaned up.
        for (var n = 0; n < 40; n++) {
          Uint8List(1 << 20)[n] = n;
        }
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
    });
    expect(late(), 0, reason: '${held()} of ${before.length} are held');
  });

  testWidgets(
    'glass that sways over a page at rest keeps no picture of where it was',
    (t) async {
      await t.runAsync(loadGlass);
      final at = ValueNotifier(Offset.zero), alive = <ui.Image>{};
      addTearDown(at.dispose);
      final created = ui.Image.onCreate, disposed = ui.Image.onDispose;
      ui.Image.onCreate = (image) {
        alive.add(image);
        created?.call(image);
      };
      ui.Image.onDispose = (image) {
        alive.remove(image);
        disposed?.call(image);
      };
      addTearDown(() {
        ui.Image.onCreate = created;
        ui.Image.onDispose = disposed;
      });
      await t.pumpWidget(
        GlassApp(
          home: Stack(
            children: [
              RepaintBoundary(
                child: Column(
                  children: [for (var i = 0; i < 12; i++) Text('Row $i')],
                ),
              ),
              Center(
                child: ValueListenableBuilder(
                  valueListenable: at,
                  builder: (context, offset, child) =>
                      Transform.translate(offset: offset, child: child),
                  child: const Glass(child: SizedBox(width: 44, height: 44)),
                ),
              ),
            ],
          ),
        ),
      );
      Future<int> sway(int frames, double turn) async {
        for (var i = 0; i < frames; i++) {
          at.value = Offset(
            2 * math.sin(i * turn),
            2 * math.cos(i * turn * .7),
          );
          await t.pump(const Duration(milliseconds: 16));
        }
        return alive.length;
      }

      final first = await sway(20, .31);
      expect(first, greaterThan(0));
      expect(await sway(60, .37), lessThanOrEqualTo(first + 2));
    },
  );
}
