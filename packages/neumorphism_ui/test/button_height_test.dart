// The three buttons of one size are one height, whatever a theme's own shape, density or fixed size.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

NeumorphicThemeData _theme({
  NeumorphicDensity? density,
  NeumorphicStyle? style,
}) {
  final colors = NeumorphicThemeData.porcelain(Brightness.light).colors;
  return NeumorphicThemeData(
    colors: colors,
    density: density,
    buttonStyle: style,
    filledButtonStyle: style,
    textButtonStyle: style,
  );
}

void main() {
  setUpAll(neumorphicLoadFonts);

  Future<List<double>> heights(
    WidgetTester tester,
    NeumorphicThemeData theme,
    NeumorphicButtonSize size, {
    double text = 1,
    Widget? icon,
  }) async {
    await tester.pumpWidget(
      NeumorphicApp(
        theme: theme,
        brightness: Brightness.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(text)),
          child: child!,
        ),
        home: Center(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              NeumorphicButton.filled(
                key: const ValueKey(0),
                size: size,
                icon: icon,
                onPressed: () {},
                child: const Text('Save'),
              ),
              NeumorphicButton(
                key: const ValueKey(1),
                size: size,
                icon: icon,
                onPressed: () {},
                child: const Text('Save'),
              ),
              NeumorphicButton.text(
                key: const ValueKey(2),
                size: size,
                icon: icon,
                onPressed: () {},
                child: const Text('Save'),
              ),
              // Out of use it keeps the height it had.
              NeumorphicButton.filled(
                key: const ValueKey(3),
                size: size,
                icon: icon,
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return [
      for (var i = 0; i < 4; i++)
        tester.getSize(find.byKey(ValueKey(i))).height,
    ];
  }

  const capsule = NeumorphicStyle(
    shape: WidgetStatePropertyAll(NeumorphicStadiumBorder(maxRadius: 40)),
  );
  final looks = {
    'the look as it ships': _theme(),
    'capsules in a roomy density': _theme(
      density: const NeumorphicDensity(horizontal: 1, vertical: 1),
      style: capsule,
    ),
    'a tall density': _theme(density: const NeumorphicDensity(vertical: 2)),
    'a height of its own': _theme(
      style: const NeumorphicStyle(
        fixedSize: WidgetStatePropertyAll(Size.fromHeight(52)),
      ),
    ),
  };
  for (final MapEntry(key: name, value: theme) in looks.entries) {
    testWidgets('$name: buttons of one size are one height', (tester) async {
      for (final size in NeumorphicButtonSize.values) {
        for (final text in [1.0, 2.0]) {
          for (final icon in [null, const Icon(IconData(0x41))]) {
            final all = await heights(
              tester,
              theme,
              size,
              text: text,
              icon: icon,
            );
            for (final height in all) {
              expect(
                height,
                moreOrLessEquals(all.first, epsilon: .1),
                reason: '${size.name}, text x$text, icon $icon: $all',
              );
            }
          }
        }
      }
    }, variant: TargetPlatformVariant.mobile());
  }

  testWidgets("a density's height is the button's", (tester) async {
    const medium = NeumorphicButtonSize.medium;
    expect(
      (await heights(
        tester,
        looks['capsules in a roomy density']!,
        medium,
      )).first,
      52,
    );
    expect((await heights(tester, looks['a tall density']!, medium)).first, 56);
  });
}
