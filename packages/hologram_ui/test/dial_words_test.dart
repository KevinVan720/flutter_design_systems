// The value of a dial stands clear of the notch that points to it.
import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

import 'support.dart';

void main() {
  setUpAll(loadSora);

  testWidgets('no value of a dial has its notch at the words', (tester) async {
    final picture = GlobalKey();
    Uint8List? first;
    for (var value = 10.0; value <= 30; value += 1) {
      await tester.pumpWidget(
        host(
          RepaintBoundary(
            key: picture,
            child: HologramDialPicker(
              value: value,
              min: 10,
              max: 30,
              semanticLabel: 'Warmth',
              // The same words, so that only the notch moves.
              format: (_, _) => '26.5 °C',
              onChanged: (_) {},
            ),
          ),
          reduce: true,
        ),
      );
      await tester.pumpAndSettle();
      final whole = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(picture),
      );
      final corner = whole.localToGlobal(Offset.zero);
      final room = tester
          .getRect(find.text('26.5 °C'))
          .shift(-corner)
          .inflate(3);
      final bytes = (await tester.runAsync(() async {
        final image = await whole.toImage();
        final data = (await image.toByteData())!;
        final cut = BytesBuilder();
        for (var y = room.top.ceil(); y < room.bottom.floor(); y++) {
          final from = (y * image.width + room.left.ceil()) * 4;
          final to = (y * image.width + room.right.floor()) * 4;
          cut.add(data.buffer.asUint8List(from, to - from));
        }
        image.dispose();
        return cut.toBytes();
      }))!;
      first ??= bytes;
      var most = 0;
      for (var i = 0; i < bytes.length; i++) {
        final apart = (bytes[i] - first[i]).abs();
        if (apart > most) most = apart;
      }
      expect(most, lessThan(24), reason: 'At $value something is there.');
    }
  });
}
