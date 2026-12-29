// The settings under Adjust: what a slider says is what the theme has, both its
// ends change the picture and hold Stint's words on a phone and on a computer,
// and a change reaches the running app as it reaches one that opens with it.
import 'dart:typed_data';

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:design_system_examples/look_settings.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

const _phone = Size(402, 874), _computer = Size(1440, 900);
const _places = [Place.today, Place.tasks, Place.projects, Place.settings];

/// Those that show only while something moves.
const _moving = {'liquid_glass: move'};

/// The values whose pictures are looked at: a slider's ends, each of the others.
Iterable<String> _shown(LookSetting<Object?> setting) => setting is LookSlider
    ? {setting.values.first, setting.values.last}
    : setting.values;

void main() {
  for (final MapEntry(key: id, value: look) in lookSettings.entries) {
    test('$id: every style lies between the ends, in light and dark alike', () {
      for (final style in look.styles) {
        final values = look.values(style);
        expect(
          values,
          look.values(style, brightness: Brightness.dark),
          reason: style,
        );
        for (final setting in look.settings.all) {
          final value = values[setting.id]!, reason = '$style: ${setting.name}';
          switch (setting) {
            case LookSlider(:final from, :final to):
              expect(
                double.parse(value),
                inInclusiveRange(from, to),
                reason: reason,
              );
            case LookSwitch() || LookChoice() || LookGround():
              expect(setting.values, contains(value), reason: reason);
          }
        }
      }
    });

    test('$id: a style takes every value it is given', () {
      for (final style in look.styles) {
        for (final setting in look.settings.all) {
          if (setting is LookGround) continue;
          for (final value in setting.values) {
            expect(
              look.values(style, changed: {setting.id: value})[setting.id],
              value,
              reason: '$style: ${setting.name}',
            );
          }
        }
      }
    });

    test('$id: what goes away with another setting is there without it', () {
      for (final setting in look.settings.all) {
        if (setting.goneWith case (final id, final value)) {
          final other = look.settings.all.firstWhere((other) => other.id == id);
          expect(other.values, contains(value), reason: setting.name);
          expect(other.values.length, greaterThan(1));
        }
      }
    });

    testWidgets('$id: every setting changes the picture', (tester) async {
      final app = await _open(tester, id, _computer);
      final first = await _pictures(tester);
      final again = await _pictures(tester);
      // An agent at work shows its seconds: such a page changes by itself.
      final steady = [
        for (final (i, picture) in first.indexed)
          if (listEquals(again[i], picture)) i,
      ];
      expect(steady.length, greaterThan(1));
      for (final setting in look.settings.all) {
        if (_moving.contains('$id: ${setting.id}')) continue;
        final own = look.values('default')[setting.id];
        for (final value in _shown(setting)) {
          if (value == own) continue;
          await _adjust(tester, app, {setting.id: value});
          final now = await _pictures(tester);
          expect(
            [
              for (final i in steady)
                if (!listEquals(now[i], first[i])) _places[i],
            ],
            isNotEmpty,
            reason: '${setting.name} at $value changes nothing',
          );
        }
      }
      await _close(tester);
    });

    for (final (device, size) in [('phone', _phone), ('computer', _computer)]) {
      testWidgets('$id, $device: the words fit at both ends', (tester) async {
        final app = await _open(tester, id, size);
        final own = await _cut(tester);
        final all = look.settings.all;
        for (final (name, values) in [
          for (final setting in all)
            for (final value in _shown(setting))
              ('${setting.name} at $value', {setting.id: value}),
          ('all at their first', {for (final s in all) s.id: s.values.first}),
          ('all at their last', {for (final s in all) s.id: s.values.last}),
        ]) {
          await _adjust(tester, app, values);
          expect(tester.takeException(), isNull, reason: name);
          expect((await _cut(tester)).difference(own), isEmpty, reason: name);
        }
        await _close(tester);
      });
    }

    testWidgets('$id: a change reaches the running app, which keeps its place '
        'and what was typed, as it reaches one that opens with it', (
      tester,
    ) async {
      final values = {for (final s in look.settings.all) s.id: s.values.last};
      // The same steps for both, so that the app is as old.
      Future<List<Uint8List>> through(Map<String, String> first) async {
        final app = await _open(tester, id, _computer, values: first);
        final host = _host(tester);
        await host.go(Place.tasks);
        await _rest(tester);
        await tester.enterText(find.byType(EditableText).first, 'pots');
        await _rest(tester);
        await _adjust(tester, app, values);
        expect(_host(tester), same(host), reason: 'the app starts anew');
        expect(find.text('pots'), findsWidgets);
        final pictures = await _pictures(tester);
        await _close(tester);
        return pictures;
      }

      final changed = await through(const {}), opened = await through(values);
      for (final (i, place) in _places.indexed) {
        expect(listEquals(changed[i], opened[i]), isTrue, reason: '$place');
      }
    });
  }

  test('an address keeps what is changed', () {
    expect(LookAdjustments.parse('corner-12_pattern-dots'), {
      'corner': '12',
      'pattern': 'dots',
    });
    expect(LookAdjustments.parse('corner-0.5_x_-3'), {'corner': '0.5'});
    expect(LookAdjustments.parse(null), isEmpty);
  });
}

/// Stint at ten o'clock, for good: its timer shows the seconds.
class _StillLaunch extends StintLaunch {
  const _StillLaunch();

  @override
  StintRepository createRepository() =>
      StintRepository(clock: () => studyMorning);
}

Future<Widget> _open(
  WidgetTester tester,
  String look,
  Size size, {
  Map<String, String> values = const {},
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // Pictures are taken at rest.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  final app = await tester.runAsync(
    () => studies.openStudy(look, const _StillLaunch()),
  );
  await _adjust(tester, app!, values);
  // What a look paints with may take a moment to load.
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 25)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
  return app;
}

Future<void> _adjust(
  WidgetTester tester,
  Widget app,
  Map<String, String> values,
) async {
  await tester.pumpWidget(LookAdjustments(values: values, child: app));
  await _rest(tester);
}

StudioHost _host(WidgetTester tester) => tester
    .widget<StudioScope>(find.byType(StudioScope).first)
    .host
    .currentState!;

Future<void> _rest(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _close(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 1));
}

/// Each of [_places] as it is drawn.
Future<List<Uint8List>> _pictures(WidgetTester tester) async {
  final all = <Uint8List>[];
  for (final place in _places) {
    await _host(tester).go(place);
    await _rest(tester);
    final view = tester.binding.renderViews.single;
    all.add(
      (await tester.runAsync(() async {
        final image = await (view.debugLayer! as OffsetLayer).toImage(
          Offset.zero & tester.view.physicalSize,
        );
        final bytes = await image.toByteData();
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!,
    );
  }
  return all;
}

/// The words on [_places] that are cut off.
Future<Set<String>> _cut(WidgetTester tester) async {
  final cut = <String>{};
  for (final place in _places) {
    await _host(tester).go(place);
    await _rest(tester);
    for (final words in tester.renderObjectList<RenderParagraph>(
      find.byType(RichText),
    )) {
      if (words.didExceedMaxLines) {
        cut.add('${place.name}: ${words.text.toPlainText()}');
      }
    }
  }
  return cut;
}
