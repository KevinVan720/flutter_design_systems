// Keys that stand side by side have one strength, one height and their words on one line, whatever each of them would be by
// itself: in every place where Keycap puts two together, in all its styles.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_parts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../example/lib/presets/keycap_presets.dart';

Widget _cancel() => KeycapButton(onPressed: () {}, child: const Text('Cancel'));
Widget _save() =>
    KeycapButton.accent(onPressed: () {}, child: const Text('Save'));

final _places = <String, Widget Function()>{
  'dialog': () => KeycapDialog(
    title: const Text('Leave the page?'),
    actions: [_cancel(), _save()],
  ),
  'sheet': () => KeycapSheet(
    title: const Text('New list'),
    footer: [_cancel(), _save()],
    child: const Text('Its name'),
  ),
  'banner': () => KeycapBanner(
    title: const Text('A new version is out'),
    actions: [_cancel(), _save()],
  ),
  'status view': () => KeycapStatusView(
    status: KeycapStatus.error,
    title: const Text('Not loaded'),
    action: _save(),
    secondaryAction: _cancel(),
  ),
  'app bar': () =>
      KeycapAppBar(title: const Text('Lists'), actions: [_cancel(), _save()]),
  'a row of an app': () {
    final keys = [_cancel(), _save()];
    return KeycapKeyLine(
      keys: keys,
      child: Row(mainAxisSize: MainAxisSize.min, spacing: 8, children: keys),
    );
  },
};

Future<void> _open(
  WidgetTester tester,
  KeycapThemeData theme,
  Widget child,
) async {
  tester.view.physicalSize = const Size(700, 700);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    KeycapApp(
      theme: theme,
      darkTheme: theme,
      home: KeycapScreen(
        scroll: false,
        body: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

(KeycapWalls, double, double, double) _key(WidgetTester tester, String words) {
  final cap = find.ancestor(
    of: find.text(words),
    matching: find.byType(AnimatedKeycapCap),
  );
  final box = tester.getRect(cap);
  return (
    tester.widget<AnimatedKeycapCap>(cap).walls,
    box.top,
    box.height,
    tester.getRect(find.text(words)).center.dy,
  );
}

void main() {
  setUpAll(keycapLoadFonts);

  KeycapThemeData quiet(KeycapThemeData theme) => theme.copyWith(
    strength: KeycapStrength.low,
    buttonStyle: KeycapButton.styleFrom(strength: KeycapStrength.half)
        .merge(theme.buttonStyle),
    accentButtonStyle: KeycapButton.styleFrom(strength: KeycapStrength.full)
        .merge(theme.accentButtonStyle),
  );

  for (final MapEntry(key: place, value: build) in _places.entries) {
    testWidgets('$place: two keys are alike', (tester) async {
      for (final preset in keycapPresets) {
        for (final brightness in Brightness.values) {
          final theme = preset.theme(brightness);
          for (final (name, theme) in [
            ('as it comes', theme),
            ('quiet', quiet(theme)),
          ]) {
            await _open(tester, theme, build());
            final cancel = _key(tester, 'Cancel');
            final save = _key(tester, 'Save');
            final reason = '${preset.id}, ${brightness.name}, $name';
            expect(cancel, save, reason: reason);
            expect(
              save.$1,
              keycapWalls(theme, theme.controlHeight, KeycapStrength.full),
              reason: reason,
            );
          }
        }
      }
    });
  }

  testWidgets('by itself a quieter key stays quiet', (tester) async {
    final theme = quiet(KeycapThemeData.light());
    await _open(tester, theme, _cancel());
    expect(
      _key(tester, 'Cancel').$1,
      keycapWalls(theme, theme.controlHeight, KeycapStrength.half),
    );
  });

  testWidgets('words without a key stand on the line of the keys', (
    tester,
  ) async {
    for (final preset in keycapPresets) {
      final theme = preset.theme(Brightness.light);
      for (final theme in [theme, quiet(theme)]) {
        await _open(
          tester,
          theme,
          KeycapDialog(
            title: const Text('Leave the page?'),
            actions: [
              KeycapButton.text(onPressed: () {}, child: const Text('Skip')),
              _save(),
            ],
          ),
        );
        expect(
          tester.getRect(find.text('Skip')).center.dy,
          closeTo(tester.getRect(find.text('Save')).center.dy, .5),
          reason: preset.id,
        );
      }
    }
  });

  testWidgets('sign keys in a bar are alike', (tester) async {
    final theme = KeycapThemeData.light().copyWith(
      strength: KeycapStrength.half,
    );
    await _open(
      tester,
      theme,
      KeycapAppBar(
        actions: [
          KeycapIconButton(
            icon: const Icon(LucideIcons.search),
            semanticLabel: 'Search',
            onPressed: () {},
          ),
          KeycapIconButton(
            style: KeycapButton.styleFrom(strength: KeycapStrength.full),
            icon: const Icon(LucideIcons.plus),
            semanticLabel: 'Add',
            onPressed: () {},
          ),
        ],
      ),
    );
    final caps = tester.widgetList<AnimatedKeycapCap>(
      find.byType(AnimatedKeycapCap),
    );
    expect({for (final cap in caps) cap.walls}, hasLength(1));
  });
}
