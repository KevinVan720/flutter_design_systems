// A bar at the foot is one row on the smallest phone, too. With five places and an
// act it broke in two at 375, and the last place stood alone under the first.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

const _english = ['Today', 'Tasks', 'Projects', 'Chats', 'Time'];
const _spanish = ['Hoy', 'Tareas', 'Proyectos', 'Chats', 'Tiempo'];

void main() {
  for (final names in [_english, _spanish]) {
    for (final act in [true, false]) {
      for (final width in [320.0, 360.0, 375.0, 402.0]) {
        for (final scale in [1.0, 1.5, 2.0]) {
          testWidgets(
            '${names.length} places${act ? ' and an act' : ''} (${names[2]}) in '
            'one row at ${width.round()}, at $scale',
            (tester) async {
              await _show(
                tester,
                width,
                scale,
                NeumorphicNavigationBar(
                  selectedIndex: 2,
                  onDestinationSelected: (_) {},
                  action: act
                      ? NeumorphicShellAction(
                          icon: NeumorphicGlyphs.plus,
                          label: 'New',
                          onPressed: (_) {},
                        )
                      : null,
                  items: [
                    for (final name in names)
                      NeumorphicNavItem(
                        label: Text(name),
                        icon: const SizedBox.square(dimension: 20),
                      ),
                  ],
                ),
              );
              _expectOneRow(tester, names, width, scale);
              if (!act) return;
              expect(
                tester.getCenter(find.bySemanticsLabel('New')).dx,
                inExclusiveRange(
                  tester.getCenter(find.text(names[2])).dx,
                  tester.getCenter(find.text(names[3])).dx,
                ),
              );
            },
          );
        }
      }
    }
    for (final (width, scale) in [(320.0, 1.0), (320.0, 2.0), (402.0, 2.0)]) {
      testWidgets(
        'the places of a shell (${names[2]}) in one row at ${width.round()}, at '
        '$scale',
        (tester) async {
          await _show(
            tester,
            width,
            scale,
            NeumorphicAppShell(
              destinations: [
                for (final name in names)
                  NeumorphicDestination(
                    label: Text(name),
                    icon: const SizedBox.square(dimension: 20),
                  ),
              ],
              branches: [for (final _ in names) (_) => const SizedBox.expand()],
            ),
          );
          _expectOneRow(tester, names, width, scale);
        },
      );
    }
  }
}

Future<void> _show(
  WidgetTester tester,
  double width,
  double scale,
  Widget child,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 740);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.runAsync(neumorphicLoadFonts);
  await tester.pumpWidget(
    NeumorphicApp(
      home: Align(alignment: Alignment.bottomCenter, child: child),
    ),
  );
  await tester.pumpAndSettle();
}

void _expectOneRow(
  WidgetTester tester,
  List<String> names,
  double width,
  double scale,
) {
  final words = [
    for (final name in names)
      tester.renderObject<RenderParagraph>(
        find.descendant(of: find.text(name), matching: find.byType(RichText)),
      ),
  ];
  final places = [
    for (final word in words) word.localToGlobal(Offset.zero) & word.size,
  ];
  for (final (i, place) in places.indexed) {
    // Beside the one before it, on its line and in its size, in one line.
    expect(place.top, closeTo(places.first.top, .5), reason: names[i]);
    expect(place.height, closeTo(places.first.height, .5), reason: names[i]);
    if (i > 0) {
      expect(place.left, greaterThanOrEqualTo(places[i - 1].right));
    }
    expect(
      words[i].getMaxIntrinsicWidth(double.infinity),
      lessThanOrEqualTo(words[i].size.width + .5),
      reason: '${names[i]} is broken',
    );
    expect(place.left, greaterThanOrEqualTo(0));
    expect(place.right, lessThanOrEqualTo(width));
  }
  // No smaller than is easy to read, and larger where the text is.
  final style = words.first.text.style!;
  expect(
    words.first.textScaler.scale(style.fontSize!),
    greaterThan(scale == 1 ? 9.5 : 10),
  );
}
