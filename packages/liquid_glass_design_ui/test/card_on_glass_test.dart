import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A card on glass, on a sheet at half height and in an inspector, is a fixed step from the glass under it, darker in the light and lighter in the
// dark, whatever lies behind the glass.
void main() {
  SceneBinding.instance;
  const phone = Size(400, 600);

  Widget rows() => const GlassListSection(
    children: [
      GlassListRow(title: SizedBox(height: 20)),
      GlassListRow(title: SizedBox(height: 20)),
    ],
  );

  Widget sheet(Widget Function(Widget list) wrap) => GlassSheet(
    open: true,
    onOpenChanged: (_) {},
    heights: const [.6, 1],
    grouped: true,
    content: (_) => wrap(ListView(children: [rows()])),
    child: const SizedBox.expand(),
  );

  // How much lighter the card is than the glass beside it, channel by channel.
  Future<List<int>> step(
    WidgetTester t,
    Widget part, {
    Size size = phone,
    required Color page,
    required Brightness brightness,
  }) async {
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      stage(
        Overlay.wrap(child: part),
        color: page,
        brightness: brightness,
        size: size,
      ),
    );
    await t.pumpAndSettle();
    final seen = await see(t),
        row = t.getRect(find.byType(GlassListRow).first),
        // On the list's own margin, and as far within the card.
        glass = seen.colour(
          Offset(row.left - 6, row.center.dy),
        ),
        card = seen.colour(Offset(row.left + 6, row.center.dy));
    return [for (var i = 0; i < 3; i++) card[i] - glass[i]];
  }

  for (final brightness in Brightness.values) {
    final by = brightness == Brightness.light ? -15 : 15;

    testWidgets('on a sheet at half height, ${brightness.name}', (t) async {
      await ready(t, size: phone);
      for (final page in const [
        Color(0xFFFFFFFF),
        Color(0xFF000000),
        Color(0xFF7FA6D8),
        Color(0xFFE04030),
      ]) {
        final seen = await step(
          t,
          sheet((list) => list),
          page: page,
          brightness: brightness,
        );
        for (final channel in seen) {
          expect(channel, closeTo(by, 2), reason: '$page: $seen');
        }
      }
    });

    testWidgets('in an inspector, ${brightness.name}', (t) async {
      const wide = Size(1000, 600);
      await ready(t, size: wide);
      final seen = await step(
        t,
        size: wide,
        GlassInspector(
          open: true,
          onOpenChanged: (_) {},
          inspector: ListView(children: [rows()]),
          child: const SizedBox.expand(),
        ),
        page: const Color(0xFF7FA6D8),
        brightness: brightness,
      );
      for (final channel in seen) {
        expect(channel, closeTo(by, 2), reason: '$seen');
      }
    });

    testWidgets(
      'while an app fades it in it is a tint of the glass, never dark of its own, ${brightness.name}',
      (t) async {
        await ready(t, size: phone);
        for (final share in const [.25, .5, .99]) {
          final seen = await step(
            t,
            sheet((list) => Opacity(opacity: share, child: list)),
            page: const Color(0xFFFFFFFF),
            brightness: brightness,
          );
          for (final channel in seen) {
            expect(
              channel.abs(),
              lessThanOrEqualTo(18),
              reason: '$share: $seen',
            );
            expect(channel * by, greaterThan(0), reason: '$share: $seen');
          }
        }
      },
    );
  }
}
