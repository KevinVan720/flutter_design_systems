// A chosen range is seen over its whole cells: a printed disc at each end and
// two unbroken lines from the one to the other, along the top and the foot of
// every day between, in light and dark mode and under each set of effects.
// The days between have no fill of their own; the plastic's bands run on.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

const _root = Key('root');
const _dpr = 2.0;

const _effects = <String, PolariscopeEffects>{
  'vivid': PolariscopeEffects.vivid,
  'standard': PolariscopeEffects.standard,
  'quiet': PolariscopeEffects.quiet,
  'plain': PolariscopeEffects.plain,
};

void main() {
  setUpAll(polariscopeLoadFonts);
  for (final MapEntry(key: name, value: effects) in _effects.entries) {
    for (final brightness in Brightness.values) {
      testWidgets("a range's lines, $name, ${brightness.name}", (tester) async {
        expect(await tester.runAsync(PolariscopeMaterial.load), isTrue);
        tester.view
          ..physicalSize = const Size(402, 480) * _dpr
          ..devicePixelRatio = _dpr;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          RepaintBoundary(
            key: _root,
            child: PolariscopeApp(
              brightness: brightness,
              effects: effects,
              home: Center(
                child: PolariscopeCard(
                  child: PolariscopeCalendar.range(
                    firstDate: DateTime(2026, 11),
                    lastDate: DateTime(2027, 2),
                    currentDate: DateTime(2026, 12, 13),
                    selectedRange: PolariscopeDateRange(
                      start: DateTime(2026, 12, 8),
                      end: DateTime(2026, 12, 12),
                    ),
                    onRangeChanged: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final page = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(_root),
        );
        final (bytes, width) = (await tester.runAsync(() async {
          final image = await page.toImage(pixelRatio: _dpr);
          final data = await image.toByteData();
          final width = image.width;
          image.dispose();
          return (data!.buffer.asUint8List(), width);
        }))!;
        // How light a pixel is, 0 to 255.
        double light(double x, double y) {
          final i = ((y * _dpr).floor() * width + (x * _dpr).floor()) * 4;
          return 0.3 * bytes[i] + 0.59 * bytes[i + 1] + 0.11 * bytes[i + 2];
        }

        final from = tester.getCenter(find.text('9')).dx;
        final to = tester.getCenter(find.text('11')).dx;
        final middle = tester.getCenter(find.text('10')).dy;
        final day = (to - from) / 2;
        // A line at [y] over [x]: how far it stands out from the plastic on
        // either side of it, the way the page asks (darker in light mode).
        double stands(double x, double y) {
          final around = (light(x, y - 2) + light(x, y + 2)) / 2;
          return brightness == Brightness.light
              ? around - light(x, y)
              : light(x, y) - around;
        }

        // Where the line is, over the first day's middle.
        double found(int way) {
          var best = 0.0;
          var at = 0.0;
          for (var d = day / 4; d <= day / 2 + 4; d += 1 / _dpr) {
            final y = middle + way * d;
            final s = stands(from, y);
            if (s > best) (best, at) = (s, y);
          }
          return at;
        }

        final top = found(-1);
        final foot = found(1);
        // To a quarter of the cell's height, as a chosen ground fills its cell.
        expect(foot - top, greaterThan(40 - 10), reason: 'from line to line');
        for (final (line, y) in [('top', top), ('foot', foot)]) {
          for (var x = from - day / 3; x <= to + day / 3; x += 1 / _dpr) {
            expect(stands(x, y), greaterThan(8), reason: 'its $line at $x');
          }
        }
      });
    }
  }
}
