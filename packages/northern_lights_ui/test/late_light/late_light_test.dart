// Light comes when its shader does, also to what was laid out before that and
// not painted yet: in a browser the whole app is, until its shaders are there.
import 'package:flutter_test/flutter_test.dart';
import 'package:northern_lights_ui/northern_lights_ui.dart';
import 'package:northern_lights_ui/src/light/surface.dart'
    show RenderAuroraSurface;

void main() {
  testWidgets('a surface laid out unseen before its shader is lit', (
    tester,
  ) async {
    Widget page({required bool shows}) => Directionality(
      textDirection: TextDirection.ltr,
      child: AuroraTheme(
        data: AuroraThemeData.light(),
        child: Visibility.maintain(
          visible: shows,
          child: Center(
            child: AuroraSurface(
              running: true,
              face: AuroraFace(
                fill: AuroraColors.light.raised,
                radius: 18,
                flare: const AuroraFlare(width: 1, height: 25),
              ),
              child: const SizedBox.square(dimension: 36),
            ),
          ),
        ),
      ),
    );

    expect(AuroraProgram.programOrNull, isNull);
    await tester.pumpWidget(page(shows: false));
    await tester.runAsync(AuroraProgram.load);
    expect(AuroraProgram.programOrNull, isNotNull);
    await tester.pumpWidget(page(shows: true));
    await tester.pump(const Duration(milliseconds: 100));

    // Only light has a picture of its own.
    final surface = tester.renderObject<RenderAuroraSurface>(
      find.byWidgetPredicate(
        (w) =>
            w is SingleChildRenderObjectWidget &&
            '${w.runtimeType}' == '_Piece',
      ),
    );
    expect(surface.isShown, isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
