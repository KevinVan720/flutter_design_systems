import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What lies on glass that folds up goes with it: no word shows on the page once the glass has left it.
void main() {
  SceneBinding.instance;

  void nothing() {}
  final menus = <String, List<GlassMenuItem>>{
    'a red row': [
      GlassMenuItem(label: 'Rename', onPressed: nothing),
      const GlassMenuItem.divider(),
      GlassMenuItem(
        label: 'Delete',
        isDestructiveAction: true,
        onPressed: nothing,
      ),
    ],
    'a red row that does nothing': [
      GlassMenuItem(label: 'Rename', onPressed: nothing),
      const GlassMenuItem(
        label: 'Delete',
        isDestructiveAction: true,
        onPressed: null,
      ),
    ],
    'a tick, a second line, a row that does nothing': [
      GlassMenuItem(label: 'Name', checked: true, onPressed: nothing),
      GlassMenuItem(
        label: 'Date',
        subtitle: 'Newest first',
        checked: false,
        onPressed: nothing,
      ),
      const GlassMenuItem(label: 'Size', onPressed: null),
      GlassMenuItem.submenu(
        label: 'More',
        items: [GlassMenuItem(label: 'Colour', onPressed: nothing)],
      ),
    ],
  };

  Future<void> folds(
    WidgetTester t,
    Widget Function(bool open, ValueChanged<bool> change) build, {
    required String what,
    required Brightness brightness,
    bool whole = false,
    double high = 90,
  }) async {
    await ready(t);
    final open = ValueNotifier(false);
    addTearDown(open.dispose);
    final dark = brightness == Brightness.dark;
    await t.pumpWidget(
      GlassApp(
        brightness: brightness,
        home: ColoredBox(
          color: Color(dark ? 0xFF203050 : 0xFF9CC4F0),
          child: ValueListenableBuilder(
            valueListenable: open,
            builder: (context, is_, _) {
              final it = build(is_, (v) => open.value = v);
              return whole
                  ? it
                  : Align(alignment: const Alignment(.8, -.9), child: it);
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    final page = await see(t);
    // A menu is opened by its button and closed by a tap beside it.
    final more = find.byWidgetPredicate((w) => w is GlassMenu),
        menu = more.evaluate().isNotEmpty;
    menu ? await t.tap(more) : open.value = true;
    await t.pumpAndSettle();
    final opened = (await see(t)).changed(page, by: 16);
    expect(opened.height, greaterThan(high), reason: '$what is open');
    menu ? await t.tapAt(const Offset(20, 460)) : open.value = false;
    var last = opened;
    for (var i = 0; i < 45; i++) {
      final now = (await see(t)).changed(page, by: 16);
      if (now.isEmpty) continue;
      // It gets a little taller as it sets off, and swings a little as it arrives.
      expect(
        last.isEmpty ||
            now.bottom <= last.bottom + 16 && now.left >= last.left - 16,
        isTrue,
        reason: '$what, picture $i: $now after $last',
      );
      last = now;
    }
  }

  for (final brightness in Brightness.values) {
    testWidgets("${brightness.name}: a picker's menu takes its rows along", (
      t,
    ) async {
      await folds(
        t,
        (open, change) => GlassMenuPicker(
          value: 'Name',
          options: const ['Name', 'Date', 'Size'],
          onChanged: (_) {},
          semanticLabel: 'More',
        ),
        what: 'the picker',
        brightness: brightness,
      );
    });

    testWidgets('${brightness.name}: an edit menu takes a red entry along', (
      t,
    ) async {
      await folds(
        t,
        whole: true,
        high: 36,
        (open, change) => Stack(
          children: [
            if (open)
              Positioned.fill(
                child: GlassEditMenu(
                  anchors: const TextSelectionToolbarAnchors(
                    primaryAnchor: Offset(220, 200),
                    secondaryAnchor: Offset(220, 222),
                  ),
                  items: [
                    GlassEditMenuItem(label: 'Copy', onPressed: nothing),
                    GlassEditMenuItem(
                      label: 'Delete',
                      isDestructiveAction: true,
                      onPressed: nothing,
                    ),
                  ],
                ),
              ),
          ],
        ),
        what: 'the edit menu',
        brightness: brightness,
      );
    });

    testWidgets(
      '${brightness.name}: a sheet that comes out of a button takes its words along',
      (t) async {
        await folds(
          t,
          whole: true,
          (open, change) => GlassSheet(
            open: open,
            onOpenChanged: change,
            from: const Key('from'),
            heights: const [.5],
            content: (context) => const Column(
              children: [
                SizedBox(height: 40),
                DefaultGlassTextTone(
                  tone: GlassTextTone.secondary,
                  child: Text('Name of the walk'),
                ),
                SizedBox(height: 20),
                GlassTextField(hintText: 'Walk'),
              ],
            ),
            child: Align(
              alignment: const Alignment(.8, .9),
              child: GlassButton(
                key: const Key('from'),
                onPressed: nothing,
                child: const Text('Name'),
              ),
            ),
          ),
          what: 'the sheet',
          brightness: brightness,
        );
      },
    );

    for (final MapEntry(:key, :value) in menus.entries) {
      testWidgets('${brightness.name}: a menu with $key takes it along', (
        t,
      ) async {
        await folds(
          t,
          (open, change) => GlassMenu(
            semanticLabel: 'More',
            items: value,
            child: const SizedBox.square(dimension: 44),
          ),
          what: key,
          brightness: brightness,
        );
      });
    }

    testWidgets(
      '${brightness.name}: a dialog that comes out of a button takes its red answer along',
      (t) async {
        await folds(
          t,
          (open, change) => GlassConfirmationDialog(
            open: open,
            onOpenChanged: change,
            title: 'Discard the walk?',
            message: 'Its photos go with it.',
            actions: [
              GlassAlertAction(
                label: 'Discard',
                isDestructiveAction: true,
                onPressed: nothing,
              ),
            ],
            child: GlassButton(
              onPressed: nothing,
              child: const Text('Discard'),
            ),
          ),
          what: 'the dialog',
          brightness: brightness,
        );
      },
    );

    testWidgets(
      '${brightness.name}: a popover takes a field and grey words along',
      (t) async {
        await folds(
          t,
          (open, change) => GlassPopover(
            open: open,
            onOpenChanged: change,
            content: (context) => const SizedBox(
              width: 220,
              height: 160,
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  const DefaultGlassTextTone(
                    tone: GlassTextTone.secondary,
                    child: const Text('Name of the walk'),
                  ),
                  const GlassTextField(hintText: 'Walk'),
                ],
              ),
            ),
            child: GlassButton(onPressed: nothing, child: const Text('Name')),
          ),
          what: 'the popover',
          brightness: brightness,
        );
      },
    );
  }
}
