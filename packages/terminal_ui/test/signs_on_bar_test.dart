// What stands before a row's words on the chosen row's bar: it is drawn in
// inverse video with the words, in a list and in a menu, so a person's block
// and a sign in a colour of the palette stand off the bar.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';
import 'package:ui_core/ui_core.dart';

import 'palettes.dart';

void main() {
  late TermThemeData seen;
  final sign = Builder(
    builder: (context) {
      seen = TermTheme.of(context);
      return const TermAvatar(name: 'Maya Reed');
    },
  );

  Future<void> show(
    WidgetTester tester,
    String id,
    Brightness brightness,
    Widget part,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final theme = termPreset(id, brightness);
    await tester.pumpWidget(
      TermApp(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        home: Align(alignment: Alignment.topCenter, child: part),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  void reads(TermThemeData page, Color bar, String where) {
    expect(seen.background, bar, reason: '$where: the bar is its ground');
    for (final slot in TermAnsi.values) {
      expect(
        RawPalette.contrastRatio(slot.of(seen.palette), bar),
        greaterThanOrEqualTo(4.45),
        reason: '$where: ${slot.name}',
      );
    }
  }

  final menu = TermMenu(
    items: [
      TermMenuItem(
        label: const Text('Sam Okafor'),
        checked: false,
        onPressed: () {},
      ),
      TermMenuItem(
        label: const Text('Maya Reed'),
        checked: true,
        leading: sign,
        onPressed: () {},
      ),
    ],
    anchorBuilder: (context, anchor) =>
        TermButton(label: const Text('open'), onPressed: anchor.toggle),
  );

  for (final id in termPalettes.map((p) => p.id)) {
    for (final brightness in Brightness.values) {
      testWidgets('a sign on the chosen bar, $id ${brightness.name}', (
        tester,
      ) async {
        final page = termPreset(id, brightness);
        await show(
          tester,
          id,
          brightness,
          TermListTile(
            leading: sign,
            title: const Text('Maya Reed'),
            selected: true,
            onTap: () {},
          ),
        );
        reads(page, page.foreground, 'list');

        await show(tester, id, brightness, menu);
        await tester.tap(find.text('open'));
        await tester.pump(const Duration(seconds: 1));
        reads(page, page.foreground, 'menu');
      });
    }
  }

  testWidgets('a sign in a menu follows the bar as the keys go over it', (
    tester,
  ) async {
    await show(tester, 'standard', Brightness.light, menu);
    final page = termPreset('standard', Brightness.light);
    await tester.tap(find.text('open'));
    await tester.pump(const Duration(seconds: 1));
    expect(seen.background, page.foreground);
    // The keys' cursor clears the chosen row's bar.
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump(const Duration(seconds: 1));
    expect(seen.background, page.background);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump(const Duration(seconds: 1));
    expect(seen.background, page.foreground);
  });

  testWidgets('a sign on a row at rest keeps the page\'s colours', (
    tester,
  ) async {
    await show(
      tester,
      'standard',
      Brightness.light,
      TermListTile(leading: sign, title: const Text('Maya'), onTap: () {}),
    );
    expect(seen, termPreset('standard', Brightness.light));
  });
}
