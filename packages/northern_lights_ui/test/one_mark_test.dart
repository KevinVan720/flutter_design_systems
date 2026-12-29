// Where the keyboard is, one thing is marked, and clearly.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

void main() {
  loadTheLight();

  double shade(Color color) => (color.r + color.g + color.b) / 3;

  Future<void> tab(WidgetTester tester, [int times = 1]) async {
    for (var i = 0; i < times; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    }
    await tester.pumpAndSettle();
  }

  // The box round [button], a field's own.
  AuroraFace field(WidgetTester tester, Finder button) => tester
      .widget<AuroraSurface>(
        find.ancestor(of: button, matching: find.byType(AuroraSurface)).last,
      )
      .face;

  testWidgets('the button of a file upload, not the box round it', (
    tester,
  ) async {
    await show(
      tester,
      AuroraFileUpload(
        labelText: 'Papers',
        buttonLabel: 'Choose a file',
        onPressed: () {},
      ),
      theme: AuroraThemeData.light(),
    );
    await tab(tester);
    final box = field(tester, find.byType(AuroraButton));
    expect(box.flare, isNull);
    expect(box.line, 0);
  });

  testWidgets('the button of a time field, not the field', (tester) async {
    await show(
      tester,
      AuroraTimeField(
        labelText: 'Starts',
        value: const AuroraTimeOfDay(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
      theme: AuroraThemeData.light(),
    );
    await tab(tester);
    expect(field(tester, find.byType(AuroraFieldButton)).flare, isNotNull);
    await tab(tester, 3);
    expect(field(tester, find.byType(AuroraFieldButton)).flare, isNull);
  });

  testWidgets('the first word of a breadcrumb has room on both sides', (
    tester,
  ) async {
    await show(
      tester,
      Padding(
        padding: const EdgeInsets.all(12),
        child: AuroraBreadcrumb(
          crumbs: [
            AuroraCrumb(label: 'Files', onPressed: () {}),
            const AuroraCrumb(label: 'Drafts'),
          ],
        ),
      ),
      theme: AuroraThemeData.light(),
    );
    await tab(tester);
    final words = tester.getRect(find.text('Files'));
    Future<double> toLine(double from, double step) async {
      for (var x = 0.5; x < 10; x++) {
        final at = Offset(from + step * x, words.top + 1);
        if ((await pixel(tester, at)).a > 0.3) return x;
      }
      return 0;
    }

    final before = await toLine(words.left, -1);
    expect(before, greaterThan(2));
    expect(before, await toLine(words.right, 1));
  });

  testWidgets('the handles of a colour picker', (tester) async {
    await show(
      tester,
      AuroraColorPicker(value: const Color(0xFF31628C), onChanged: (_) {}),
      theme: AuroraThemeData.light(),
    );
    // Down the handle of the shades: how many of its pixels are nearly black.
    Future<int> dark() async {
      final box = tester.getRect(find.byType(AuroraColorPicker));
      var count = 0;
      final hsv = HSVColor.fromColor(const Color(0xFF31628C));
      final handle =
          box.topLeft +
          Offset(box.width * hsv.saturation, 160 * (1 - hsv.value));
      for (var y = -16.0; y < 16; y++) {
        if (shade(await pixel(tester, handle + Offset(0, y))) < 0.15) count++;
      }
      return count;
    }

    expect(await dark(), 0);
    await tab(tester);
    expect(await dark(), greaterThanOrEqualTo(3));
  });

  testWidgets('the line between two steps is one line', (tester) async {
    await show(
      tester,
      const AuroraStepProgress(
        steps: ['Cart', 'Address', 'Review'],
        currentStep: 1,
      ),
      theme: AuroraThemeData.dark(),
      width: 361,
    );
    final from = tester.getCenter(find.text('Cart')).dx + 22;
    final to = tester.getCenter(find.text('2')).dx - 22;
    final y = tester.getCenter(find.text('2')).dy.floorToDouble();
    final shades = {
      for (var x = from; x < to; x++) await pixel(tester, Offset(x, y)),
    };
    expect(shades, hasLength(1));
  });

  testWidgets('a radio of a group lights under a mouse that comes before any '
      'touch, and has the line after a key alone', (tester) async {
    await show(
      tester,
      AuroraRadioGroup<int>(
        options: const [1, 2],
        groupValue: 1,
        labelOf: (option) => 'Way $option',
        onChanged: (_) {},
      ),
      theme: AuroraThemeData.light(),
    );
    Set<WidgetState> second() => tester
        .widgetList<AuroraSurface>(find.byType(AuroraSurface))
        .last
        .states;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Way 2')));
    await tester.pumpAndSettle();
    expect(second(), {WidgetState.hovered});
    await mouse.down(tester.getCenter(find.text('Way 2')));
    await mouse.up();
    await tester.pumpAndSettle();
    expect(second(), isNot(contains(WidgetState.focused)));
    await tab(tester, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(second(), contains(WidgetState.focused));
  });
}
