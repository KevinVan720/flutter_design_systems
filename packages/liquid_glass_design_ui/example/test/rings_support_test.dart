import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'support/rings.dart';

// What walks along the rings sees one that is cut off, and only that, also on a part drawn smaller than it is laid out: a switch in a form.
void main() {
  Future<List<String>> walk(
    WidgetTester t, {
    required bool form,
    required bool cut,
  }) async {
    const window = Size(600, 300);
    t.view
      ..physicalSize = window * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.runAsync(loadGlass);
    final part = GlassSwitch(
      value: true,
      semanticLabel: 'Reminders',
      onChanged: (_) {},
    );
    final Widget whole = cut ? ClipRect(child: part) : part;
    await t.pumpWidget(
      GlassApp(
        home: GlassSizes.desktop(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: form
                ? GlassListSection(
                    margin: EdgeInsets.zero,
                    children: [
                      GlassListRow(
                        title: const Text('Reminders'),
                        trailing: whole,
                      ),
                    ],
                  )
                : Center(child: whole),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    final (:rings, :faults) = await walkRings(
      t,
      window: window,
      accent: const Color(0xFF0088FF),
      name: (_) => 'The switch',
    );
    expect(rings, 1);
    return faults;
  }

  for (final form in [true, false]) {
    final where = form ? 'in a list' : 'on a page';
    testWidgets('a whole ring $where is no fault', (t) async {
      expect(await walk(t, form: form, cut: false), isEmpty);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a ring $where that is cut off is found', (t) async {
      expect(await walk(t, form: form, cut: true), hasLength(1));
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
