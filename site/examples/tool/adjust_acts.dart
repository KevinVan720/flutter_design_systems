// Measures on which component's page which setting under Adjust changes
// something, for site/adjust_acts.json: a slider that changes nothing on the
// page it stands on looks broken. site/tool/adjust_acts.mjs runs it, one design
// system at a time.
//
// It draws each component's first example in the default style, with each
// setting at both ends and every choice, and compares with the picture without:
// at rest, then while it moves by itself, with its first control pressed, and
// with what that opens.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show CheckedState, Tristate;

import 'package:design_system_examples/look_settings.dart';
import 'package:design_system_examples/preview_look.dart';
import 'package:design_system_examples/preview_page.dart';
import 'package:design_system_examples/preview_platform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart' show LookSetting, LookSlider;

/// When a setting is seen: at rest, once the first control has opened or
/// changed something, the pointer still on it, or while it is pressed.
enum _Seen { rest, open, press }

/// The design systems whose controls answer a finger on a phone in a way of
/// their own: Liquid Glass's tabs are glass only under one. In the others a
/// press looks on a phone as it does on a computer.
const _ownOnPhone = {'liquid_glass'};

/// Liquid Glass's tint changes a part by a step or two over a plain page, and by
/// far more with something under it: there every change counts.
const _byAStep = {'liquid_glass'};

/// Nobody sees a pixel change by less than [_faintest] of its 255 steps, or
/// fewer pixels than [_pixels]. The more faintly they change the more of them
/// it takes: their steps, each squared, come to [_enough] together, as 40
/// pixels have it with 25 steps and 1000 with 5. From [_little] on somebody
/// sees it who knows what to look for.
const _faintest = 4, _pixels = 40, _enough = 25000, _little = 4000;

/// A page to compare on: a component's example in light or dark mode, on a
/// computer or on a phone.
typedef _Page = ({
  String component,
  WidgetBuilder example,
  Brightness brightness,
  bool phone,
});

typedef _Values = Map<String, String>;

void measureActs(String id, Future<PreviewLook> Function() load) {
  testWidgets('what acts where in $id', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await _Measure(tester, id, (await tester.runAsync(load))!).run();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  }, timeout: Timeout.none);
}

class _Measure {
  _Measure(this.tester, this.id, this.preview);

  final WidgetTester tester;
  final String id;
  final PreviewLook preview;

  late final look = lookSettings[id]!;
  late final own = look.values('default');
  late final settings = look.settings.all;
  late final _anyStep = _byAStep.contains(id);

  Future<void> run() async {
    const only = String.fromEnvironment('only'),
        out = String.fromEnvironment('out');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.processText,
      (_) async => const <String, String>{},
    );
    final acts = <String, Map<String, String>>{};
    final first = <String, WidgetBuilder>{};
    for (final MapEntry(:key, :value) in preview.examples.entries) {
      first.putIfAbsent(key.split('/').first, () => value);
    }
    for (final MapEntry(key: component, value: example) in first.entries) {
      if (only.isNotEmpty && !only.split(',').contains(component)) continue;
      acts[component] = await _component(component, example);
    }
    if (out.isNotEmpty) File(out).writeAsStringSync(jsonEncode(acts));
  }

  /// By setting, when it is seen: on a computer in light and in dark mode, and
  /// on a phone in both, a letter each and - where it never is.
  Future<Map<String, String>> _component(
    String component,
    WidgetBuilder example,
  ) async {
    final about = jsonDecode(
      File('lib/components/$component/component.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final overlay = about.containsKey('opens') || about['group'] == 'Overlays';
    final alike = !_ownOnPhone.contains(id);
    final seen = {for (final setting in settings) setting.id: <_Seen?>[]};
    // What is seen at rest because it moves by itself, as in the light.
    final moving = <String>{};
    // What changes only faintly on a page, one set for each.
    final faint = <Set<String>>[];
    for (final phone in [false, true]) {
      for (final brightness in Brightness.values.reversed) {
        final page = (
          component: component,
          example: example,
          brightness: brightness,
          phone: phone,
        );
        faint.add({});
        final atRest = await _atRest(page, faint.last);
        final hidden = [
          for (final setting in settings)
            if (!atRest.contains(setting.id)) setting,
        ];
        // Only what opens may hold other surfaces in the dark than in the light.
        final asInLight = brightness == Brightness.dark && !overlay;
        final asBefore = phone && alike || asInLight;
        final played = hidden.isEmpty || asBefore
            ? const <String, _Seen>{}
            : await _played(page, hidden, about);
        for (final MapEntry(key: setting, value: found) in seen.entries) {
          final before = asBefore
              ? found[phone && alike ? found.length - 2 : found.length - 1]
              : null;
          found.add(
            atRest.contains(setting)
                ? _Seen.rest
                : before != _Seen.rest || moving.contains(setting)
                ? before ?? played[setting]
                : null,
          );
          if (played[setting] == _Seen.rest) moving.add(setting);
        }
      }
    }
    // A card's corners that are clear in the dark and faint in the light are
    // there in both.
    for (final MapEntry(key: setting, value: found) in seen.entries) {
      if (!found.contains(_Seen.rest)) continue;
      for (final (i, settings) in faint.indexed) {
        if (settings.contains(setting)) found[i] = _Seen.rest;
      }
    }
    // Glass over black may be the same at both ends, and over white it isn't.
    if (_anyStep) {
      for (final found in seen.values) {
        for (final at in const [0, 2]) {
          final when = [?found[at], ?found[at + 1]]
            ..sort((a, b) => a.index - b.index);
          if (when.isNotEmpty) found.fillRange(at, at + 2, when.first);
        }
      }
    }
    return {
      for (final MapEntry(key: setting, value: found) in seen.entries)
        if (found.any((when) => when != null))
          setting: [for (final when in found) when?.name[0] ?? '-'].join(),
    };
  }

  /// The settings that are seen on [page] as it opens; those that are seen only
  /// just go into [faint].
  Future<Set<String>> _atRest(_Page page, Set<String> faint) async {
    final found = <String>{};
    for (final MapEntry(key: around, value: group) in _around(settings)) {
      await _show(page, around);
      var base = await _picture();
      await _load();
      var mask = _differing(base, await _picture());
      // It was still loading, or it moves by itself.
      if (mask.isNotEmpty) {
        base = await _picture();
        await _load();
        mask = _differing(base, await _picture());
      }
      // Where a page moves by itself, each picture is of an app just opened.
      final alive = mask.isNotEmpty;
      if (alive) {
        await _show(page, around);
        mask.addAll(_differing(base, await _picture()));
      }
      for (final setting in group) {
        for (final value in _shown(setting)) {
          await (alive ? _show : _change)(page, {...around, setting.id: value});
          final sum = _changes(base, await _picture(), mask);
          if (sum >= _little) faint.add(setting.id);
          if (sum >= _enough) {
            found.add(setting.id);
            break;
          }
        }
      }
      if (alive) continue;
      // A page that doesn't come back to what it was says nothing.
      await _change(page, around);
      if (_seen(base, await _picture(), mask)) {
        for (final setting in group) {
          if (!found.remove(setting.id)) continue;
          for (final value in _shown(setting)) {
            await _show(page, {...around, setting.id: value});
            if (_seen(base, await _picture(), mask)) {
              found.add(setting.id);
              break;
            }
          }
        }
      }
    }
    return found;
  }

  /// When those of [hidden] are seen that are not as [page] opens.
  Future<Map<String, _Seen>> _played(
    _Page page,
    List<LookSetting<Object?>> hidden,
    Map<String, Object?> about,
  ) async {
    final found = <String, _Seen>{};
    for (final MapEntry(key: around, value: group) in _around(hidden)) {
      final base = await _play(page, around, about);
      final again = await _play(page, around, about);
      final masks = [
        for (final (i, (_, picture)) in base.indexed)
          _differing(picture, again[i].$2),
      ];
      // Where all of them together change nothing, none does by itself.
      var some = group.length == 1;
      for (final values in [
        {for (final setting in group) setting.id: _shown(setting).first},
        {for (final setting in group) setting.id: _shown(setting).last},
      ]) {
        if (some) break;
        final now = await _play(page, {...around, ...values}, about);
        some =
            now.length != base.length ||
            base.indexed.any(
              (moment) =>
                  _seen(moment.$2.$2, now[moment.$1].$2, masks[moment.$1]),
            );
      }
      if (!some) continue;
      for (final setting in group) {
        for (final value in _shown(setting)) {
          final now = await _play(page, {...around, setting.id: value}, about);
          for (final (i, (moment, picture)) in base.indexed) {
            if (i >= now.length || !_seen(picture, now[i].$2, masks[i])) {
              continue;
            }
            final before = found[setting.id];
            if (before == null || moment.index < before.index) {
              found[setting.id] = moment;
            }
          }
          if (found[setting.id] == _Seen.open) break;
        }
      }
    }
    return found;
  }

  /// Pictures of [page] with its movements: at rest, and while its first control,
  /// if it has one, is pointed at, pressed and let go.
  Future<List<(_Seen, Uint8List)>> _play(
    _Page page,
    _Values values,
    Map<String, Object?> about,
  ) async {
    final semantics = tester.ensureSemantics();
    await _show(page, values, still: false);
    final control = _control();
    semantics.dispose();
    final pictures = <(_Seen, Uint8List)>[];
    Future<void> take(_Seen when) async =>
        pictures.add((when, await _picture()));
    Future<void> pump(int milliseconds) =>
        tester.pump(Duration(milliseconds: milliseconds));
    await take(_Seen.rest);
    if (control == null) return pictures;
    final at = control.at;
    final pointer = await tester.createGesture(
      kind: page.phone ? PointerDeviceKind.touch : PointerDeviceKind.mouse,
    );
    if (!page.phone) {
      await pointer.addPointer(location: Offset.zero);
      await pointer.moveTo(at);
      await pump(16);
      await pump(200);
    }
    if (about['opens'] == 'hover' && !page.phone) {
      await pump(800);
      await pump(800);
      await take(_Seen.open);
    } else {
      await pointer.down(at);
      for (final (i, wait) in [16, 60, 120].indexed) {
        if (control.slides) await pointer.moveBy(Offset(8.0 * i, 0));
        await pump(wait);
        await take(_Seen.press);
      }
      // Under a finger it opens when that has rested on it.
      if (about['opens'] == 'hover') await pump(600);
      await pointer.up();
      await pump(16);
      await pump(80);
      await take(_Seen.press);
      if (about['openText'] case final String text) {
        await tester.enterText(find.byType(EditableText).first, text);
      }
      await _settle();
      await take(_Seen.open);
    }
    if (!page.phone) await pointer.removePointer();
    return pictures;
  }

  /// The first control on the page, as a screen reader comes to it, by its
  /// middle: where one of several is chosen, the first other one, for a press
  /// on the chosen one changes nothing.
  ({Offset at, bool slides})? _control() {
    ({Offset at, bool slides})? chosen, other;
    void search(SemanticsNode node, Matrix4 above) {
      final transform = above.clone();
      if (node.transform case final own?) transform.multiply(own);
      final data = node.getSemanticsData();
      final slides = data.hasAction(SemanticsAction.increase);
      if (!node.isMergedIntoParent &&
          !node.rect.isEmpty &&
          (slides ||
              data.hasAction(SemanticsAction.tap) ||
              data.hasAction(SemanticsAction.longPress))) {
        final rect = MatrixUtils.transformRect(transform, node.rect);
        // The page itself takes a press to let go of a field.
        if (rect.size != tester.view.physicalSize) {
          final flags = data.flagsCollection;
          // A finger takes a slider by its knob.
          final value = slides
              ? double.tryParse(RegExp(r'^\d+').stringMatch(data.value) ?? '')
              : null;
          final found = (
            at: value == null || value > 100
                ? rect.center
                : Offset(rect.left + rect.width * value / 100, rect.center.dy),
            slides: slides,
          );
          if (flags.isSelected == Tristate.isTrue ||
              flags.isInMutuallyExclusiveGroup &&
                  flags.isChecked == CheckedState.isTrue) {
            chosen ??= found;
          } else {
            other = found;
          }
        }
      }
      for (final child in node.debugListChildrenInOrder(
        DebugSemanticsDumpOrder.traversalOrder,
      )) {
        if (other != null) return;
        search(child, transform);
      }
    }

    search(
      tester
          .binding
          .renderViews
          .single
          .owner!
          .semanticsOwner!
          .rootSemanticsNode!,
      Matrix4.identity(),
    );
    return other ?? chosen;
  }

  /// The [settings] by the values that have to stand round them for them to do
  /// something.
  Iterable<MapEntry<_Values, List<LookSetting<Object?>>>> _around(
    List<LookSetting<Object?>> settings,
  ) {
    final groups = <String, MapEntry<_Values, List<LookSetting<Object?>>>>{};
    for (final setting in settings) {
      final _Values around = {};
      if (setting.goneWith case (final other, final value)
          when own[other] == value) {
        around[other] = look.settings.all
            .firstWhere((setting) => setting.id == other)
            .values
            .firstWhere((other) => other != value);
      }
      groups
          .putIfAbsent('$around', () => MapEntry(around, []))
          .value
          .add(setting);
    }
    return groups.values;
  }

  /// The values to compare with the style's own: a slider's ends, each of the
  /// others.
  Iterable<String> _shown(LookSetting<Object?> setting) =>
      (setting is LookSlider
              ? {setting.values.last, setting.values.first}
              : setting.values)
          .where((value) => value != own[setting.id]);

  var _navigator = GlobalKey<NavigatorState>();
  var _app = 0;

  /// Opens [page] anew, with [values]; [still], without its movements.
  Future<void> _show(_Page page, _Values values, {bool still = true}) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    tester.takeException();
    tester.view
      ..physicalSize = page.phone ? const Size(390, 640) : const Size(942, 640)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: still);
    _navigator = GlobalKey<NavigatorState>();
    _app++;
    await _change(page, values);
    await _load();
  }

  /// Waits for what is on its way: pictures and typefaces take a moment.
  Future<void> _load() async {
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 8)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
    await _settle();
  }

  /// Changes the settings of the running app to [values].
  Future<void> _change(_Page page, _Values values) async {
    await tester.pumpWidget(
      previewOn(
        previewPlatform({
          'width': page.phone ? '390' : '1440',
        }, android: preview.android),
        adjusted: values,
        child: PreviewPage(
          key: ValueKey(_app),
          look: preview,
          component: page.component,
          example: page.example,
          navigator: _navigator,
          brightness: page.brightness,
        ),
      ),
    );
    await _settle();
  }

  Future<void> _settle() async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
  }

  Future<Uint8List> _picture() async {
    tester.takeException();
    final view = tester.binding.renderViews.single;
    return (await tester.runAsync(() async {
      final image = await (view.debugLayer! as OffsetLayer).toImage(
        Offset.zero & tester.view.physicalSize,
      );
      final bytes = await image.toByteData();
      image.dispose();
      return bytes!.buffer.asUint8List();
    }))!;
  }

  /// The pixels, by their place, in which [a] and [b] can be told apart.
  Set<int> _differing(Uint8List a, Uint8List b) {
    final one = Uint32List.sublistView(a), other = Uint32List.sublistView(b);
    return {
      for (var i = 0; i < one.length; i++)
        if (one[i] != other[i] && (_anyStep || _step(a, b, i) >= _faintest)) i,
    };
  }

  /// How much [a] and [b] differ, outside what [mask] says changes by itself, up
  /// to [_enough]: the steps of their pixels, each squared.
  int _changes(Uint8List a, Uint8List b, Set<int> mask) {
    final one = Uint32List.sublistView(a), other = Uint32List.sublistView(b);
    var pixels = 0, sum = 0;
    for (var i = 0; i < one.length; i++) {
      if (one[i] == other[i] || mask.contains(i)) continue;
      if (_anyStep) return _enough;
      final step = _step(a, b, i);
      if (step < _faintest) continue;
      sum += step * step;
      if (++pixels >= _pixels && sum >= _enough) return _enough;
    }
    return pixels < _pixels ? 0 : math.min(sum, _enough - 1);
  }

  /// Whether anybody sees that [a] and [b] differ.
  bool _seen(Uint8List a, Uint8List b, Set<int> mask) =>
      _changes(a, b, mask) >= _enough;
}

/// How far pixel [i] of [a] is from the one of [b], in the channel that changes
/// most.
int _step(Uint8List a, Uint8List b, int i) {
  var most = 0;
  for (var channel = i * 4; channel < i * 4 + 4; channel++) {
    final step = (a[channel] - b[channel]).abs();
    if (step > most) most = step;
  }
  return most;
}
