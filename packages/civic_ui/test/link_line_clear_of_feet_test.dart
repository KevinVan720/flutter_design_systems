// Under a pointer a link's line is 3 thick. It stands clear of the letters' feet: over them it cut the tails off, and a
// "pay" read as "pav".
// ignore_for_file: implementation_imports
import 'dart:convert';

import 'package:civic_ui/civic_ui.dart';
import 'package:civic_ui/src/civic/parts/link_face.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _scale = 4.0;

final _shot = GlobalKey();

void main() {
  // The look's own letters: the test font's have no feet.
  setUpAll(() async {
    final fonts =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final font in fonts.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(
        'packages/civic_ui/${(font['family'] as String).split('/').last}',
      );
      for (final face in (font['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(face['asset'] as String));
      }
      await loader.load();
    }
  });

  for (final size in [16.0, 19.0, 36.0]) {
    testWidgets('the line clears the feet of letters of $size', (tester) async {
      Future<(int, int)> ink(Set<WidgetState> states) async {
        await tester.pumpWidget(
          CivicApp(
            debugShowCheckedModeBanner: false,
            theme: CivicThemeData.light(),
            home: Center(
              child: RepaintBoundary(
                key: _shot,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CivicLinkText(
                    states: states,
                    textStyle: TextStyle(fontSize: size),
                    child: const Text('Apply, pay, query'),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final (rows, width) = await _rows(tester);
        // A row the line fills holds ink nearly all along; the letters don't.
        final line = rows.indexWhere((n) => n > width * .8);
        final feet = rows.lastIndexWhere((n) => n > 0);
        return (line, feet);
      }

      // With no line the letters' feet are the lowest ink.
      final (none, feet) = await ink({WidgetState.disabled});
      expect(none, -1);
      final (line, _) = await ink({WidgetState.hovered});
      expect(line, greaterThan(feet));
    });
  }
}

/// How many pixels of each row hold ink, and how wide the words are.
Future<(List<int>, int)> _rows(WidgetTester tester) async {
  final box =
      _shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final (ByteData data, int width) = (await tester.runAsync(() async {
    final image = await box.toImage(pixelRatio: _scale);
    final bytes = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    return (bytes, width);
  }))!;
  final rows = List<int>.filled(data.lengthInBytes ~/ 4 ~/ width, 0);
  for (var y = 0; y < rows.length; y++) {
    for (var x = 0; x < width; x++) {
      if (data.getUint8((y * width + x) * 4 + 3) > 60) rows[y]++;
    }
  }
  return (rows, width - (16 * _scale).round());
}
