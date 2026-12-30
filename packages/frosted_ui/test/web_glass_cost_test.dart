// What Frosted's glass costs a browser. There every pane that blurs for itself
// is a copy of the window and several passes over it, in every frame: a page of
// cards stood at some thirty. Under FrostedApp's RawBackdropScope a card draws
// from one kept picture of the page's light, and only what the page moves under
// is blurred. A test runs on a desktop engine: debugShares has it draw as a
// browser does.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:frosted_ui/src/frosted/parts/plain_web.dart';
import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart';
import 'package:ui_core/ui_core.dart';

// The presets are the example app's; a test reads them from there.
// ignore_for_file: avoid_relative_lib_imports
import '../example/lib/presets/frosted_presets.dart';

Widget _app(FrostedThemeData theme, Widget home) => FrostedApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  darkTheme: theme,
  brightness: theme.isDark ? Brightness.dark : Brightness.light,
  home: home,
);

// Cards, words between them, a list, buttons, a chart: what a page has.
Widget _page({Widget? foot, List<Widget> actions = const []}) =>
    FrostedScaffold(
      topBar: FrostedAppBar(title: const Text('Today'), actions: actions),
      footer: foot,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          for (var i = 0; i < 8; i++) ...[
            Text('Heading $i'),
            FrostedCard(child: SizedBox(height: 120, child: Text('Card $i'))),
            FrostedListSection(
              rows: [
                for (var j = 0; j < 3; j++)
                  FrostedListTile(title: Text('Row $j'), onPressed: () {}),
              ],
            ),
            Row(
              spacing: 8,
              children: [
                FrostedButton.glass(onPressed: () {}, child: const Text('Go')),
                FrostedButton(onPressed: () {}, child: const Text('Send')),
              ],
            ),
          ],
        ],
      ),
    );

void _phone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(402 * 3, 780 * 3)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

// The page stands, and all that is kept has been made, one picture in a frame.
// Glass the page moved under gets its own after five seconds.
Future<void> _rest(WidgetTester tester) async {
  await tester.pumpAndSettle();
  for (final still in const [Duration.zero, Duration(seconds: 6)]) {
    await tester.pump(still);
    for (var i = 0; i < 10; i++) {
      tester.binding.scheduleForcedFrame();
      await tester.pump(const Duration(milliseconds: 16));
    }
  }
}

// A frame in which only something else changes, a caret say.
Future<({int blurs, int alone, int kept, int made})> _still(
  WidgetTester tester,
) async {
  tester.binding.scheduleForcedFrame();
  await tester.pump(const Duration(milliseconds: 16));
  return RawBackdropScope.debugFrame;
}

void main() {
  setUp(() {
    RawBackdropScope.debugShares = true;
    frostedOnWeb = true;
  });
  tearDown(() {
    RawBackdropScope.debugShares = null;
    frostedOnWeb = kIsWeb;
  });

  // One blur is the bar's, that the page goes under. [more] is what else the
  // page moves under.
  Future<void> scrolls(
    WidgetTester tester, {
    int more = 0,
    bool glass = true,
  }) async {
    await _rest(tester);
    final drag = await tester.startGesture(const Offset(200, 500));
    for (var i = 0; i < 24; i++) {
      await drag.moveBy(const Offset(0, -16));
      await tester.pump(const Duration(milliseconds: 16));
      final frame = RawBackdropScope.debugFrame;
      expect(frame.alone, 0, reason: 'frame $i: $frame');
      if (i < 2) continue;
      expect(frame.blurs, lessThanOrEqualTo(1 + more), reason: '$i: $frame');
      if (glass) expect(frame.kept, greaterThan(2), reason: '$i: $frame');
    }
    await drag.up();
    await _rest(tester);
    final frame = await _still(tester);
    expect((frame.blurs, frame.alone), (0, 0));
  }

  for (final brightness in Brightness.values) {
    for (final preset in frostedPresets) {
      testWidgets(
        '${preset.name}, ${brightness.name}: a scrolled page blurs '
        'for its bar alone',
        // The speckle of a preset with grain is made once, and kept.
        experimentalLeakTesting: LeakTesting.settings.withIgnoredAll(),
        (tester) async {
          _phone(tester);
          await tester.pumpWidget(_app(preset.theme(brightness), _page()));
          // Porcelain's panes are solid.
          await scrolls(tester, glass: preset.id != 'porcelain');
        },
      );
    }
    for (final thickness in FrostedGlassThickness.values) {
      testWidgets('${thickness.name}, ${brightness.name}: a scrolled page '
          'blurs for its bar alone', (tester) async {
        _phone(tester);
        await tester.pumpWidget(
          _app(
            FrostedThemeData.opal(brightness).copyWith(thickness: thickness),
            _page(),
          ),
        );
        await scrolls(tester);
      });
    }
  }

  testWidgets('a footer the page goes under is a second blur', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        FrostedThemeData.opal(),
        _page(
          foot: FrostedButton(onPressed: () {}, child: const Text('Save')),
        ),
      ),
    );
    await scrolls(tester, more: 1);
  });

  // The focused field's own glass clears a little, which reads what is behind it.
  testWidgets('writing touches no glass but the field', (tester) async {
    _phone(tester);
    await tester.pumpWidget(
      _app(
        FrostedThemeData.opal(),
        _page(
          foot: FrostedTextField(labelText: 'Message', onChanged: (_) {}),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await _rest(tester);
    var words = '';
    for (final letter in 'On Friday'.split('')) {
      words += letter;
      await tester.enterText(find.byType(EditableText), words);
      await tester.pump(const Duration(milliseconds: 90));
      final frame = RawBackdropScope.debugFrame;
      expect(frame.alone, 0, reason: '"$words" $frame');
      expect(frame.blurs, lessThanOrEqualTo(1), reason: '"$words" $frame');
      expect(frame.kept, greaterThan(4), reason: '"$words" $frame');
    }
  });

  for (final (name, blurs, open)
      in <(String, int, void Function(BuildContext))>[
        (
          'a dialog',
          // The soft veil over the page, and the dialog.
          2,
          (context) => showFrostedDialog<void>(
            context,
            builder: (context) => FrostedDialog(
              title: const Text('Delete this note?'),
              confirmLabel: const Text('Delete'),
              onConfirm: () {},
              cancelLabel: const Text('Cancel'),
              onCancel: () {},
            ),
          ),
        ),
        (
          'a sheet',
          2,
          (context) => showFrostedBottomSheet<void>(
            context,
            builder: (context) => const FrostedBottomSheet(
              title: Text('Sort by'),
              child: SizedBox(height: 200, child: Text('Newest')),
            ),
          ),
        ),
        (
          'a menu',
          1,
          (context) => showFrostedMenu<int>(
            context,
            items: const [
              FrostedMenuItem(0, Text('Rename')),
              FrostedMenuItem(1, Text('Delete')),
            ],
          ),
        ),
      ]) {
    testWidgets('$name over a page blurs for itself alone, and not at all '
        'once it stands', (tester) async {
      _phone(tester);
      late BuildContext at;
      await tester.pumpWidget(
        _app(
          FrostedThemeData.opal(),
          _page(
            actions: [
              Builder(
                builder: (context) {
                  at = context;
                  return FrostedIconButton(
                    const Icon(FrostedGlyphs.more),
                    semanticLabel: 'More',
                    onPressed: () => open(context),
                  );
                },
              ),
            ],
          ),
        ),
      );
      await _rest(tester);
      open(at);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        final frame = RawBackdropScope.debugFrame;
        expect(frame.alone, 0, reason: '$i: $frame');
        expect(frame.blurs, lessThanOrEqualTo(blurs), reason: '$i: $frame');
      }
      // The veil gets its picture first, then what stands on it.
      await _rest(tester);
      await _rest(tester);
      final frame = await _still(tester);
      expect((frame.blurs, frame.alone), (0, 0), reason: '$frame');
    });
  }
}
