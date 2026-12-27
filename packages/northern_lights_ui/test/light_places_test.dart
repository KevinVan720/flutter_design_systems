// Where the light, the line of focus and the shadow fall.
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';

import 'support.dart';

void _none() {}

void main() {
  loadTheLight();

  Future<TestGesture> pointer(WidgetTester tester) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    return mouse;
  }

  for (final direction in TextDirection.values) {
    testWidgets('a dial shows its colours up to the knob, ${direction.name}', (
      tester,
    ) async {
      await show(
        tester,
        AuroraDialPicker(value: 90, onChanged: (_) {}, semanticLabel: 'Volume'),
        direction: direction,
      );
      final lit = await colour(tester);
      expect(lit.most, greaterThan(80));
      // The colours are strongest at the knob, past the top of the dial.
      expect(
        lit.at,
        direction == TextDirection.ltr ? greaterThan(0.5) : lessThan(0.5),
      );
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('a one-digit hour stands beside its colon, ${direction.name}', (
      tester,
    ) async {
      await show(
        tester,
        AuroraTimeField(
          labelText: 'Starts',
          value: const AuroraTimeOfDay(hour: 9, minute: 15),
          alwaysUse24HourFormat: false,
          onChanged: (_) {},
        ),
        direction: direction,
      );
      final hour = tester.getRect(find.text('9'));
      final colon = tester.getRect(find.text(':'));
      final minute = tester.getRect(find.text('15'));
      final before = colon.left - hour.right;
      final after = minute.left - colon.right;
      expect(before, greaterThanOrEqualTo(0));
      expect((before - after).abs(), lessThanOrEqualTo(3));
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  for (final (name, part) in [
    ('link', const AuroraLink(onPressed: _none, child: Text('Field guide'))),
    (
      'crumb',
      const AuroraBreadcrumb(
        crumbs: [
          AuroraCrumb(label: 'Projects', onPressed: _none),
          AuroraCrumb(label: 'Open studio'),
        ],
      ),
    ),
  ]) {
    for (final (look, theme) in [
      ('dark', AuroraThemeData.dark()),
      ('light', AuroraThemeData.light()),
    ]) {
      testWidgets('a $name has a line of light under a pointer, '
          '$look', (tester) async {
        await show(tester, part, theme: theme);
        expect((await colour(tester)).most, lessThan(12));
        final mouse = await pointer(tester);
        await mouse.moveTo(tester.getCenter(find.byType(Text).first));
        await tester.pumpAndSettle();
        expect((await colour(tester)).most, greaterThan(60));
        await tester.pumpWidget(const SizedBox());
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }

  testWidgets('only the last star given has the line of focus', (tester) async {
    await show(
      tester,
      AuroraRating(value: 3, onChanged: (_) {}, semanticLabel: 'Rating'),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    List<double> lines() => [
      for (final piece in tester.widgetList<AuroraSurface>(
        find.byType(AuroraSurface),
      ))
        piece.face.line,
    ];
    expect(lines(), [0, 0, 1, 0, 0]);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(lines().where((line) => line > 0), hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a shadow falls evenly to both sides and further down', (
    tester,
  ) async {
    await show(
      tester,
      const Padding(
        padding: EdgeInsets.all(80),
        child: AuroraSurface(
          face: AuroraFace(fill: Color(0xFFFFFFFF), radius: 14, lift: 20),
          child: SizedBox(width: 120, height: 80),
        ),
      ),
      theme: AuroraThemeData.light(),
    );
    final box = tester.getRect(find.byType(AuroraSurface));
    Future<double> dark(Offset place) async =>
        (await pixel(tester, place)).a * 255;
    final left = await dark(box.centerLeft - const Offset(12, 0));
    final right = await dark(box.centerRight + const Offset(11, 0));
    final above = await dark(box.topCenter - const Offset(0, 12));
    final below = await dark(box.bottomCenter + const Offset(0, 11));
    final far = await dark(box.centerLeft - const Offset(75, 0));
    expect((left - right).abs(), lessThanOrEqualTo(2));
    expect(left, greaterThan(6));
    expect(below, greaterThan(above));
    expect(far, lessThanOrEqualTo(1));
    await tester.pumpWidget(const SizedBox());
  });
}
