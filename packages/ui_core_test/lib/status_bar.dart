/// Tests a design system runs on its app: the signs of the phone's status bar
/// (the time, the battery) stand out from the page under them.
///
/// A phone doesn't look at the page: it draws the signs light or dark as the app
/// last told it. An app in dark on a phone in light needs light signs.
///
/// ```dart
/// testStatusBar(
///   app: (brightness, home) => PlannerApp(brightness: brightness, home: home),
///   pages: {
///     'a page with a top bar': (context) => const PlannerPage(
///       topBar: PlannerTopBar(title: Text('Today')),
///       body: SizedBox.expand(),
///     ),
///   },
/// );
/// ```
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Tests that the status bar's signs fit the page under them, on iOS and on
/// Android.
///
/// [app] makes the design system's app, light or dark, with a home. Each page is
/// drawn in both while the phone itself is in the other mode: an empty one, and
/// each of [pages], such as one with the design system's top bar. What the app
/// told the phone is held against the pixels under the bar.
///
/// A page that says it for itself, with an [AnnotatedRegion] of its own, keeps
/// the last word.
void testStatusBar({
  required Widget Function(Brightness brightness, Widget home) app,
  Map<String, WidgetBuilder> pages = const {},
}) {
  const phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  final all = <String, WidgetBuilder>{
    'an empty page': (context) => const SizedBox.expand(),
    ...pages,
  };
  for (final MapEntry(key: name, value: page) in all.entries) {
    for (final brightness in Brightness.values) {
      testWidgets('the status bar over $name in ${brightness.name}', (
        tester,
      ) async {
        final said = await _show(
          tester,
          brightness,
          app(brightness, Builder(builder: page)),
        );
        final ground = await _groundUnderTheBar(tester);
        final signs = _signs(said);
        expect(
          signs,
          isNotNull,
          reason: 'The app says nothing about the status bar.',
        );
        // The better of the two the phone can draw.
        final better = ground < .18 ? Brightness.light : Brightness.dark;
        expect(
          signs,
          better,
          reason:
              'The page under the status bar is '
              '${better == Brightness.light ? 'dark' : 'light'}, and its '
              'signs are ${signs!.name}.',
        );
      }, variant: phones);
    }
  }

  testWidgets("a page's own word on the status bar wins", (tester) async {
    for (final own in [SystemUiOverlayStyle.light, SystemUiOverlayStyle.dark]) {
      final said = await _show(
        tester,
        Brightness.light,
        app(
          Brightness.light,
          AnnotatedRegion<SystemUiOverlayStyle>(
            value: own,
            child: const SizedBox.expand(),
          ),
        ),
      );
      expect(
        _signs(said),
        own.statusBarIconBrightness,
        reason: 'The app overrules a page of its own.',
      );
    }
  }, variant: phones);
}

const double _barHeight = 48;

// Shows [app] on a phone in the other mode, and returns what it told the phone.
Future<Map<Object?, Object?>?> _show(
  WidgetTester tester,
  Brightness brightness,
  Widget app,
) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(390, 844)
    ..padding = const FakeViewPadding(top: _barHeight)
    ..viewPadding = const FakeViewPadding(top: _barHeight);
  addTearDown(tester.view.reset);
  tester.platformDispatcher.platformBrightnessTestValue =
      brightness == Brightness.dark ? Brightness.light : Brightness.dark;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

  // The same word is not sent twice: something else first.
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Color(0x01000000)),
  );
  await tester.pumpWidget(const SizedBox.expand());

  Map<Object?, Object?>? said;
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'SystemChrome.setSystemUIOverlayStyle') {
      said = call.arguments as Map<Object?, Object?>;
    }
    return null;
  });
  addTearDown(
    () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
  );
  await tester.pumpWidget(RepaintBoundary(child: app));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  return said;
}

// Whether the phone draws light or dark signs: Android is told the signs' own
// brightness, iOS that of the page under them.
Brightness? _signs(Map<Object?, Object?>? said) {
  Brightness? read(String key) => switch (said?[key]) {
    'Brightness.light' => Brightness.light,
    'Brightness.dark' => Brightness.dark,
    _ => null,
  };
  if (defaultTargetPlatform == TargetPlatform.android) {
    return read('statusBarIconBrightness');
  }
  return switch (read('statusBarBrightness')) {
    Brightness.light => Brightness.dark,
    Brightness.dark => Brightness.light,
    null => null,
  };
}

// The luminance of the middle one of the pixels under the status bar.
Future<double> _groundUnderTheBar(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!;
  });
  final width = boundary.size.width.round();
  final all = <double>[
    for (var y = 0; y < _barHeight; y += 4)
      for (var x = 0; x < width; x += 4)
        () {
          final at = (y * width + x) * 4;
          return Color.fromARGB(
            255,
            bytes!.getUint8(at),
            bytes.getUint8(at + 1),
            bytes.getUint8(at + 2),
          ).computeLuminance();
        }(),
  ]..sort();
  return all[all.length ~/ 2];
}
