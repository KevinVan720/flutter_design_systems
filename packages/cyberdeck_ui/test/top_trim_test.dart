// The trim along the top of an app bar, a rail and a sidebar runs under the status bar. It ran over the signs there, along
// the screen's edge, where a phone's corner cut it.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _statusBar = 50;
const _places = [
  CyberdeckDestination(icon: Text('T'), label: Text('Today')),
  CyberdeckDestination(icon: Text('W'), label: Text('Work')),
];

void main() {
  for (final (name, size, across) in [
    ('an app bar', const Size(402, 874), 402),
    ('a rail', const Size(834, 1112), 80),
    ('a sidebar', const Size(1366, 1024), 240),
  ]) {
    for (final direction in TextDirection.values) {
      testWidgets('$name, ${direction.name}', (tester) async {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1
          ..padding = FakeViewPadding(top: _statusBar.toDouble());
        addTearDown(tester.view.reset);
        final screen = GlobalKey();
        await tester.pumpWidget(
          CyberdeckApp(
            home: Directionality(
              textDirection: direction,
              child: RepaintBoundary(
                key: screen,
                child: name == 'an app bar'
                    ? const CyberdeckScreen(
                        topBar: CyberdeckAppBar(title: Text('Today')),
                        body: SizedBox(height: 200),
                      )
                    : CyberdeckScaffold(
                        destinations: _places,
                        selectedIndex: 0,
                        onDestinationSelected: (_) {},
                        body: const SizedBox.expand(),
                      ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        final pixels = await tester.runAsync(() async {
          final boundary =
              screen.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await boundary.toImage();
          final bytes = await image.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          image.dispose();
          return bytes!;
        });
        // The colours of row [y], over the part from its start.
        Set<int> row(int y) {
          final wide = size.width.round();
          final from = direction == TextDirection.ltr ? 1 : wide - across + 1;
          return {
            for (var x = from; x < from + across - 2; x++)
              pixels!.getUint32((y * wide + x) * 4, Endian.big),
          };
        }

        expect(
          {for (var y = 0; y < _statusBar; y++) ...row(y)},
          hasLength(1),
          reason: 'nothing over the status bar',
        );
        expect(
          row(_statusBar + 1).length,
          greaterThan(1),
          reason: 'the trim under it',
        );
      });
    }
  }
}
