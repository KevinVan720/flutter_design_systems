// The names of a bar are one size: where the longest has no room, all of them
// are set smaller, not that one alone.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const english = ['Today', 'Tasks', 'Projects', 'Chats', 'Time'];
  const spanish = ['Hoy', 'Tareas', 'Proyectos', 'Chats', 'Horas'];
  Map<String, Widget> partsOf(List<String> names) => {
    'tabs': KeycapTabBar<int>(
      tabs: [
        for (final name in names)
          KeycapSegment(value: names.indexOf(name), label: Text(name)),
      ],
      value: 0,
      onChanged: (_) {},
    ),
    'segmented button': KeycapSegmentedButton<int>(
      segments: [
        for (final name in names)
          KeycapSegment(value: names.indexOf(name), label: Text(name)),
      ],
      selected: const {0},
      onSelectionChanged: (_) {},
    ),
    'navigation bar': KeycapNavigationBar(
      destinations: [
        for (final name in names)
          KeycapDestination(
            icon: const SizedBox.square(dimension: 9),
            label: Text(name),
          ),
      ],
      selectedIndex: 0,
      onDestinationSelected: (_) {},
    ),
    'navigation rail': SizedBox(
      height: 640,
      child: KeycapNavigationRail(
        destinations: [
          for (final name in names)
            KeycapDestination(
              icon: const SizedBox.square(dimension: 9),
              label: Text(name),
            ),
        ],
        selectedIndex: 0,
        onDestinationSelected: (_) {},
      ),
    ),
  };
  for (final names in [english, spanish]) {
    for (final part in partsOf(names).keys) {
      for (final (width, scale) in [
        for (final width in [320.0, 360.0, 402.0])
          for (final scale in [1.0, 1.3, 2.0]) (width, scale),
      ]) {
        testWidgets('$part, ${names[2]}, at ${width.round()}, text $scale', (
          tester,
        ) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 740);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await tester.pumpWidget(
            KeycapApp(
              debugShowCheckedModeBanner: false,
              home: Center(child: partsOf(names)[part]),
            ),
          );
          await tester.pumpAndSettle();
          // How large each name shows, whatever it was set in.
          final sizes = {
            for (final name in names)
              name: switch (tester.renderObject<RenderParagraph>(
                find
                    .descendant(
                      of: find.textContaining(
                        RegExp('^$name\$', caseSensitive: false),
                      ),
                      matching: find.byType(RichText),
                      matchRoot: true,
                    )
                    .first,
              )) {
                final words =>
                  words.textScaler.scale(words.text.style!.fontSize!) *
                      words.getTransformTo(null).storage[0].abs(),
              },
          };
          for (final MapEntry(key: name, value: size) in sizes.entries) {
            expect(
              size,
              closeTo(sizes.values.first, .05),
              reason: '$name in $sizes',
            );
          }
        });
      }
    }
  }
}
