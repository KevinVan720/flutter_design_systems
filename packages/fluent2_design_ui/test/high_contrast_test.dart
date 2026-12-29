// Someone who asks the system for more contrast gets Fluent's high contrast,
// without the app doing anything, in light mode too. The setting changed
// nothing.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _black = Color(0xFF000000), _white = Color(0xFFFFFFFF);
const _bright = Color(0xFF1AEBFF);

void main() {
  void ask(WidgetTester tester, {required bool more}) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(highContrast: more);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  final own = Fluent2ThemeData.lapis().copyWith(
    density: Fluent2Density.compact,
    shapeScheme: const RawShapeScheme(corners: RawCornerScale(medium: 11)),
  );
  late Fluent2ThemeData theme, media;
  final page = Builder(
    builder: (context) {
      theme = Fluent2Theme.of(context);
      media = Fluent2Theme.darkOf(context);
      return const Text('Today');
    },
  );

  testWidgets('it follows the system, there and back', (tester) async {
    await tester.pumpWidget(Fluent2App(light: own, home: page));
    await tester.pumpAndSettle();
    expect(theme.background, own.background);

    ask(tester, more: true);
    await tester.pumpAndSettle();
    expect(theme.background, _black);
    expect(theme.colors.neutralForeground1, _white);
    expect(theme.colors.neutralStroke1, _white);
    expect(theme.colors.neutralForeground1Selected, _bright);
    expect(theme.sharedColors.paletteRedForeground2, _white);
    expect(theme.solidAcrylic, isTrue);
    expect(theme.shadows.shadow16, isEmpty);
    expect(media.background, _black);
    expect(theme.density, own.density, reason: 'the app keeps its sizes');
    expect(theme.shapeScheme, own.shapeScheme);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.dark);

    ask(tester, more: false);
    await tester.pumpAndSettle();
    expect(theme.background, own.background);
    expect(SystemChrome.latestStyle?.statusBarBrightness, Brightness.light);
  });

  testWidgets('a part in a theme of its own follows too', (tester) async {
    ask(tester, more: true);
    await tester.pumpWidget(
      Fluent2App(
        home: Fluent2Theme(
          data: Fluent2ThemeData.lapis(Brightness.dark, Fluent2Flavor.windows),
          child: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(theme.background, _black);
    expect(theme.flavor, Fluent2Flavor.windows);
  });

  testWidgets('an app with a high contrast of its own keeps it', (
    tester,
  ) async {
    ask(tester, more: true);
    await tester.pumpWidget(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQueryData.fromView(View.of(context))
              .copyWith(highContrast: false),
          child: Fluent2App(light: own, home: page),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(theme.background, own.background);
  });

  test('high contrast of high contrast is itself', () {
    expect(own.highContrast.highContrast, own.highContrast);
  });
}
