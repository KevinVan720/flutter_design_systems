// A key throws the shadow a real one does: long and soft while it stands, short once it is down, away from the light at
// the top of the reading start, and with no colour in it.
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

import 'support/painted.dart';

const _frame = ValueKey('frame');
const _margin = 40;
const _key = Size(120, 48);

/// What a key [travel] down on its switch paints on the case of [theme], and
/// how wide that picture is.
Future<(Uint8List, int)> _paint(
  WidgetTester tester,
  KeycapThemeData theme,
  double travel, {
  TextDirection direction = TextDirection.ltr,
}) async {
  tester.view.physicalSize = const Size(400, 400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final colors = theme.colors;
  await tester.pumpWidget(
    Directionality(
      textDirection: direction,
      child: KeycapTheme(
        data: theme,
        child: Center(
          child: RepaintBoundary(
            key: _frame,
            child: ColoredBox(
              color: colors.background,
              child: Padding(
                padding: EdgeInsets.all(_margin.toDouble()),
                child: SizedBox.fromSize(
                  size: _key,
                  child: KeycapCap(
                    decoration: KeycapCapDecoration.of(
                      colors.alpha,
                      colors,
                    ).copyWith(travel: travel),
                    walls: theme.profile.walls(_key.height),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return (
    await paintedPixels(tester, find.byKey(_frame)),
    _key.width.round() + 2 * _margin,
  );
}

/// How much darker than the case the picture is at [x], [y], all three
/// channels together.
int _dark((Uint8List, int) picture, int x, int y) {
  final (pixels, width) = picture;
  var sum = 0;
  for (var k = 0; k < 3; k++) {
    sum += pixels[k] - pixels[(y * width + x) * 4 + k];
  }
  return sum;
}

/// How many pixels the shadow runs on in front of the key.
int _long((Uint8List, int) picture) {
  final foot = _margin + _key.height.round();
  var n = 0;
  while (n < _margin && _dark(picture, picture.$2 ~/ 2, foot + n) >= 3) {
    n++;
  }
  return n;
}

void main() {
  for (final (name, profile) in [
    ('classic', KeycapProfile.classic),
    ('sa', KeycapProfile.sa),
    ('dsa', KeycapProfile.dsa),
    ('xda', KeycapProfile.xda),
    ('chiclet', KeycapProfile.chiclet),
  ]) {
    testWidgets('the shadow draws in as a $name key goes down', (tester) async {
      final theme = KeycapThemeData(
        colors: KeycapColors.light,
        profile: profile,
      );
      final lengths = [
        for (final travel in [0.0, .25, .55, .8, 1.0])
          _long(await _paint(tester, theme, travel)),
      ];
      expect(
        lengths,
        [...lengths]..sort((a, b) => b.compareTo(a)),
        reason: 'it never grows on the way down',
      );
      expect(lengths.first, greaterThan(lengths[2]), reason: '$lengths');
      expect(lengths[2], greaterThan(lengths.last), reason: '$lengths');
      expect(lengths.first, greaterThanOrEqualTo(lengths.last * 2));
    });
  }

  testWidgets('a tall key throws a longer one than a flat key', (tester) async {
    Future<int> of(KeycapProfile profile) async => _long(
      await _paint(
        tester,
        KeycapThemeData(colors: KeycapColors.light, profile: profile),
        0,
      ),
    );
    final tall = await of(KeycapProfile.sa);
    final own = await of(KeycapProfile.classic);
    final flat = await of(KeycapProfile.chiclet);
    expect(tall, greaterThan(own));
    expect(own, greaterThan(flat));
  });

  testWidgets('it falls away from the reading start', (tester) async {
    for (final direction in TextDirection.values) {
      final picture = await _paint(
        tester,
        KeycapThemeData.light(),
        0,
        direction: direction,
      );
      final y = _margin + _key.height ~/ 2;
      int beside(int from, int step) =>
          [for (var i = 0; i < 12; i++) _dark(picture, from + step * i, y)]
              .reduce((a, b) => a + b);
      final left = beside(_margin - 1, -1);
      final right = beside(_margin + _key.width.round(), 1);
      if (direction == TextDirection.ltr) {
        expect(right, greaterThan(left * 1.5));
      } else {
        expect(left, greaterThan(right * 1.5));
      }
    }
  });

  testWidgets('nothing round a key is lighter than the case', (tester) async {
    for (final theme in [KeycapThemeData.light(), KeycapThemeData.dark()]) {
      for (final travel in [0.0, .55, 1.0]) {
        final (pixels, width) = await _paint(tester, theme, travel);
        final height = pixels.length ~/ 4 ~/ width;
        for (var y = 0; y < height; y++) {
          for (var x = 0; x < width; x++) {
            final on =
                x >= _margin - 1 &&
                x <= width - _margin &&
                y >= _margin - 1 &&
                y <= height - _margin;
            if (on) continue;
            for (var k = 0; k < 3; k++) {
              expect(
                pixels[(y * width + x) * 4 + k],
                lessThanOrEqualTo(pixels[k] + 1),
                reason: 'at $x, $y, $travel down',
              );
            }
          }
        }
      }
    }
  });
}
