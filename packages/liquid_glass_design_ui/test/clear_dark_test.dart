import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Clear glass turns dark for everyone who asks for less transparency or more contrast, and where it isn't glass at all: then the words on it
// are light, on a light page too. A sheet turns into one of regular glass, light on a light page, with dark words.
void main() {
  SceneBinding.instance;

  const clear = GlassKind.clear, table = bool.fromEnvironment('TABLE');
  const out = String.fromEnvironment('OUT');

  // The letters of a test's font are squares, which show their colour whole.
  const x = 'XX', words = Text(x);
  const icon = SizedBox.square(dimension: 20);
  final about = GlobalKey();

  final parts = <String, Widget Function()>{
    'glass': () => const Glass(
      kind: clear,
      child: Padding(padding: EdgeInsets.all(14), child: words),
    ),
    'a button': () => GlassButton(kind: clear, onPressed: () {}, child: words),
    'a button that is off': () =>
        const GlassButton(kind: clear, onPressed: null, child: words),
    'a tinted button': () => GlassButton(
      kind: clear,
      tint: const Color(0xFF0088FF),
      onPressed: () {},
      child: words,
    ),
    'a group of buttons': () => GlassButtonGroup(
      kind: clear,
      items: [
        GlassBarItem(label: words, onPressed: () {}),
        GlassBarItem(label: const Text('BB'), onPressed: () {}),
      ],
    ),
    'a tinted group': () => GlassButtonGroup(
      kind: clear,
      tint: const Color(0xFF0088FF),
      items: [GlassBarItem(label: words, onPressed: () {})],
    ),
    'a line of a toolbar': () =>
        const GlassBarStatus(kind: clear, child: words),
    'a tab bar': () => SizedBox(
      width: 380,
      child: GlassTabBar(
        kind: clear,
        index: 0,
        onChanged: (_) {},
        tabs: const [
          GlassTab(icon: icon, label: 'AA'),
          GlassTab(icon: icon, label: x),
          GlassTab(icon: icon, label: 'CC'),
          GlassTab(icon: icon, label: 'DD'),
        ],
      ),
    ),
    'a strip of tabs': () => GlassTabBar.strip(
      kind: clear,
      index: 0,
      onChanged: (_) {},
      tabs: const [
        GlassTab(label: 'AA'),
        GlassTab(label: x),
      ],
    ),
    'a search field': () => const GlassSearchField(kind: clear, hintText: x),
    'a search field with words': () => GlassSearchField(
      kind: clear,
      controller: TextEditingController(text: x),
    ),
    'a search in a toolbar': () => const GlassToolbar(
      children: [GlassToolbarSearch(kind: clear, hintText: x)],
    ),
    'a one-time code': () => GlassOtpField(
      kind: clear,
      length: 4,
      controller: RawOtpController(length: 4, initialValue: '1234'),
    ),
    'a split button': () => GlassSplitButton(
      kind: clear,
      label: words,
      onPressed: () {},
      items: [GlassMenuItem(label: 'A', onPressed: () {})],
    ),
    'a menu\'s button': () => GlassMenu(
      kind: clear,
      semanticLabel: 'Menu',
      items: [GlassMenuItem(label: 'A', onPressed: () {})],
      child: const Padding(padding: EdgeInsets.all(14), child: words),
    ),
    'a menu picker': () => GlassMenuPicker<int>(
      kind: clear,
      glass: true,
      value: 0,
      options: const [0, 1],
      labelOf: (_) => x,
      onChanged: (_) {},
    ),
    'glass that unfolds': () => GlassUnfold(
      kind: clear,
      open: false,
      content: (_) => const SizedBox(width: 200, height: 100),
      child: const Padding(padding: EdgeInsets.all(14), child: words),
    ),
    'glass that has unfolded': () => GlassUnfold(
      kind: clear,
      open: true,
      content: (_) => const Padding(padding: EdgeInsets.all(40), child: words),
      child: const SizedBox.square(dimension: 48),
    ),
    'a popover': () => GlassPopover(
      kind: clear,
      open: true,
      content: (_) => const Padding(padding: EdgeInsets.all(30), child: words),
      child: const SizedBox.square(dimension: 48),
    ),
    'a tip of a tour': () => GlassTour(
      kind: clear,
      index: 0,
      onChanged: (_) {},
      steps: [GlassTourStep(target: about, title: x, message: 'message')],
      child: SizedBox.square(key: about, dimension: 48),
    ),
    'a card at a link': () => GlassHoverCard(
      kind: clear,
      openDelay: Duration.zero,
      content: (_) => const Padding(padding: EdgeInsets.all(30), child: words),
      child: const Text('link'),
    ),
    'a sheet': () => GlassSheet(
      kind: clear,
      open: true,
      heights: const [.5],
      content: (_) => const Center(child: words),
      child: const SizedBox.expand(),
    ),
    'a sheet at its full height': () => GlassSheet(
      kind: clear,
      open: true,
      heights: const [.5, 1],
      height: 1,
      content: (_) => const Center(child: words),
      child: const SizedBox.expand(),
    ),
  };

  for (final brightness in Brightness.values) {
    for (final (state, glass, dense, contrast) in [
      ('as glass', true, false, false),
      ('with less transparency', true, true, false),
      ('with more contrast', true, false, true),
      ('without glass', false, false, false),
      ('without glass and with more contrast', false, false, true),
    ]) {
      if (glass && !dense && !contrast && !table) continue;
      group('${brightness.name}, $state:', () {
        for (final MapEntry(key: name, value: part) in parts.entries) {
          testWidgets(name, (t) async {
            await ready(t);
            final dark = brightness == Brightness.dark,
                page = dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
            await t.pumpWidget(
              stage(
                GlassHost(
                  pageColor: page,
                  toasts: false,
                  child: Overlay.wrap(
                    child: GlassSettings(
                      glass: glass,
                      child: Center(child: part()),
                    ),
                  ),
                ),
                color: page,
                brightness: brightness,
                dense: dense,
                contrast: contrast,
              ),
            );
            await t.pump(const Duration(milliseconds: 16));
            if (name == 'a card at a link') {
              final mouse = await t.createGesture(
                kind: PointerDeviceKind.mouse,
              );
              await mouse.addPointer(location: Offset.zero);
              addTearDown(mouse.removePointer);
              await mouse.moveTo(t.getCenter(find.text('link')));
            }
            for (var i = 0; i < 90; i++) {
              await t.pump(const Duration(milliseconds: 16));
            }
            final seen = await see(t);
            final at = t.getRect(
              find.text(name == 'a one-time code' ? '1' : x).last,
            );
            double lum(List<int> c) =>
                .2126 * c[0] + .7152 * c[1] + .0722 * c[2];
            // What lies beside the words, and the furthest from it within them.
            final beside = seen.colour(at.centerLeft - const Offset(3, 0)),
                pane = lum(beside);
            var far = pane;
            for (var i = 0.0; i < math.min(at.width, 60); i++) {
              final here = lum(seen.colour(at.centerLeft + Offset(i, 0)));
              if ((here - pane).abs() > (far - pane).abs()) far = here;
            }
            if (table) {
              debugPrint(
                'ROW|$name|${brightness.name}|$state|${pane.round()}|${far.round()}',
              );
              if (out.isNotEmpty) {
                File(
                  '$out/${'${brightness.name}~$state~$name'.replaceAll(' ', '_')}.rgba',
                ).writeAsBytesSync(seen.rgba);
              }
              return;
            }
            expect(
              pane < 128 ? far - pane : pane - far,
              greaterThan(40),
              reason: 'words of ${far.round()} on ${pane.round()}',
            );
          });
        }
      });
    }
  }
}
