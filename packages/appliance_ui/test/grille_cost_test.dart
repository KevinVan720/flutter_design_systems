// A perforated housing has a thousand holes, and costs a page no more than a plain one: they are
// drawn once and repeated.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('a grille is three areas of color (${brightness.name})', (
      tester,
    ) async {
      await tester.pumpWidget(
        ApplianceTheme(
          data: ApplianceThemeData(
            colors: brightness == Brightness.dark
                ? ApplianceColors.dark
                : ApplianceColors.light,
            texture: const ApplianceTexture(
              kind: ApplianceTextureKind.perforated,
            ),
          ),
          child: const Directionality(
            textDirection: TextDirection.ltr,
            child: SizedBox.expand(child: ApplianceHousing()),
          ),
        ),
      );
      final drawn = <Symbol>[];
      expect(
        find.byType(ApplianceHousing),
        paints..everything((method, arguments) {
          if (!const {#save, #translate, #restore}.contains(method)) {
            drawn.add(method);
          }
          return true;
        }),
      );
      // The plastic, the holes and their lit lower lips.
      expect(drawn, [#drawRect, #drawRect, #drawRect]);
    });
  }

  testWidgets('no hole is cut by the edge of its housing', (tester) async {
    // The holes stand 8 apart: of 100 by 43 the sixth row and the thirteenth column have
    // their middle outside.
    await tester.pumpWidget(
      ApplianceTheme(
        data: ApplianceThemeData(
          colors: ApplianceColors.light,
          texture: const ApplianceTexture(
            kind: ApplianceTextureKind.perforated,
          ),
        ),
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(width: 100, height: 43, child: ApplianceHousing()),
          ),
        ),
      ),
    );
    final areas = <Rect>[];
    expect(
      find.byType(ApplianceHousing),
      paints..everything((method, arguments) {
        if (method == #drawRect &&
            (arguments[1] as Paint).shader is ImageShader) {
          areas.add(arguments[0] as Rect);
        }
        return true;
      }),
    );
    expect(areas, everyElement(Offset.zero & const Size(96, 40)));
    expect(areas, hasLength(2));
  });
}
