// The theme's bezel sets how wide every chrome rim is, and what a framed part
// holds moves with it.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:streamline_ui/streamline_ui.dart';

const _picture = ValueKey('picture');

Future<void> _app(WidgetTester tester, double? bezel, Widget part) async {
  final theme = StreamlineThemeData.light();
  await tester.pumpWidget(
    StreamlineApp(
      theme: bezel == null
          ? theme
          : theme.copyWith(shapes: theme.shapes.copyWith(bezel: bezel)),
      home: Center(
        child: RepaintBoundary(
          key: _picture,
          child: Padding(padding: const EdgeInsets.all(12), child: part),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<Uint8List> _drawn(
  WidgetTester tester,
  double? bezel,
  Widget part,
) async {
  await _app(tester, bezel, part);
  final box = tester.renderObject<RenderRepaintBoundary>(find.byKey(_picture));
  final bytes = await tester.runAsync(() async {
    final image = await box.toImage();
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

void main() {
  const words = SizedBox(key: ValueKey('words'), width: 80, height: 40);

  final parts = <String, Widget>{
    'a card': const StreamlineCard(child: words),
    'a key': StreamlineButton(onPressed: () {}, child: const Text('Save')),
    'keys in a group': StreamlineButtonGroup(
      items: [
        for (final day in const ['Mon', 'Tue'])
          StreamlineButtonGroupItem(label: day, onPressed: () {}),
      ],
    ),
    'a field': const SizedBox(width: 200, child: StreamlineTextField()),
    'a gauge': const StreamlineGauge(value: .4),
    'a tag': const StreamlineTag(label: 'New'),
  };

  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name draws the theme\'s bezel', (tester) async {
      final own = await _drawn(tester, null, part);
      expect(await _drawn(tester, 3, part), own);
      expect(await _drawn(tester, 6, part), isNot(own));
      expect(tester.takeException(), isNull);
      expect(await _drawn(tester, 1, part), isNot(own));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('what a frame holds moves with it', (tester) async {
    Future<double> room(double bezel, Widget part, Type type) async {
      await _app(tester, bezel, part);
      return tester.getRect(find.byKey(const ValueKey('words'))).left -
          tester.getRect(find.byType(type)).left;
    }

    const card = StreamlineCard(child: words);
    expect(await room(3, card, StreamlineCard), 22);
    expect(await room(7, card, StreamlineCard), 26);
    // A thinner one leaves the room as it is.
    expect(await room(1, card, StreamlineCard), 22);

    const picture = SizedBox.square(
      dimension: 200,
      child: StreamlineMedia(aspectRatio: null, child: words),
    );
    expect(await room(3, picture, StreamlineMedia), 6);
    expect(await room(6, picture, StreamlineMedia), 12);
  });
}
