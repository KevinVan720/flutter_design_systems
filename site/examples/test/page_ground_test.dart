// The page behind Stint is given the colour that the app stands on
// (lib/page_ground.dart), light and dark: the one along the edges of its pages.
import 'dart:convert';
import 'dart:io';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:design_system_examples/page_ground.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

/// Those whose ground has no one colour: light and shade, or colours that run.
const uneven = {'appliance', 'frosted', 'hyper', 'studio'};

int _apart(Color a, Color b) => [
  (a.r - b.r).abs(),
  (a.g - b.g).abs(),
  (a.b - b.b).abs(),
].map((by) => (by * 255).round()).reduce((a, b) => a > b ? a : b);

void main() {
  for (final look in looks) {
    for (final appearance in [Appearance.light, Appearance.dark]) {
      testWidgets('$look, ${appearance.name}', (tester) async {
        tester.view
          ..physicalSize = const Size(402, 874)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final app = await tester.runAsync(
          () => studies.openStudy(look, StintLaunch(appearance: appearance)),
        );
        Color? told;
        final shot = GlobalKey();
        await tester.pumpWidget(
          PageGround(
            onGround: (ground) => told = ground,
            child: RepaintBoundary(key: shot, child: app),
          ),
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
        final data = (await tester.runAsync(() async {
          final picture =
              shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await picture.toImage();
          final data = await image.toByteData();
          image.dispose();
          return data!;
        }))!;
        final edges = <Color>[
          for (var y = 100; y < 700; y += 4)
            for (final x in [0, 401])
              Color.fromARGB(
                255,
                data.getUint8((y * 402 + x) * 4),
                data.getUint8((y * 402 + x) * 4 + 1),
                data.getUint8((y * 402 + x) * 4 + 2),
              ),
        ];
        expect(told, isNotNull);
        final off = [for (final edge in edges) _apart(edge, told!)]..sort();
        debugPrint(
          'GROUND $look ${appearance.name} ${told!.toARGB32().toRadixString(16)} ${off[off.length ~/ 2]} ${off.last}',
        );
        // Half of the edges at least: a wide row may lie there too.
        expect(
          off[off.length ~/ 2],
          lessThanOrEqualTo(uneven.contains(look) ? 90 : 12),
        );
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
