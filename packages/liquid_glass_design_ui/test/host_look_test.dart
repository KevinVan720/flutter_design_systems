import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// What opens over a page follows the app as it turns dark, and has the look of a GlassHost round the part of the page that opened it.
void main() {
  const orange = GlassAccent(
    light: Color(0xFFCC5500),
    dark: Color(0xFFFF9944),
    highContrastLight: Color(0xFFAA4400),
    highContrastDark: Color(0xFFFFBB77),
  );
  late BuildContext opener;
  // What the panel says to what lies on it.
  late ({Brightness light, Color ink, Color accent, GlassStyle style}) heard;
  final hears = Builder(
    builder: (context) {
      heard = (
        light: MediaQuery.platformBrightnessOf(context),
        ink: DefaultTextStyle.of(context).style.color!,
        accent: GlassScope.accentOf(context),
        style: GlassScope.styleOf(context),
      );
      return const SizedBox(height: 30, child: Text('Heard'));
    },
  );
  final part = Builder(
    builder: (context) {
      opener = context;
      return const SizedBox.expand();
    },
  );

  // An app whose page lies on its navigator, or on one of the page's own as where a tab bar stays over all pages.
  Widget app(Brightness light, Widget home, {required bool own}) => GlassApp(
    brightness: light,
    home: own
        ? Navigator(
            onGenerateRoute: (_) => GlassPageRoute<void>(builder: (_) => home),
          )
        : home,
  );
  bool pale(Color ink) => ink.computeLuminance() > .5;

  for (final own in [false, true]) {
    for (final (what, open) in <(String, void Function())>[
      ('a sheet', () => showGlassSheet<void>(opener, builder: (_) => hears)),
      (
        'an alert',
        () => showGlassAlert(
          opener,
          title: 'Delete?',
          content: hears,
          actions: [GlassAlertAction(label: 'OK', onPressed: () {})],
        ),
      ),
    ]) {
      final where = own ? "a navigator of the page's own" : "the app's";
      testWidgets('$what on $where turns dark with the app', (t) async {
        await ready(t);
        await t.pumpWidget(app(Brightness.light, part, own: own));
        open();
        await t.pumpAndSettle();
        expect(heard.light, Brightness.light);
        await t.pumpWidget(app(Brightness.dark, part, own: own));
        await t.pumpAndSettle();
        expect(heard.light, Brightness.dark);
        expect(pale(heard.ink), isTrue);
      });

      testWidgets(
        '$what on $where has the look of the host round what opened it, and keeps it',
        (t) async {
          await ready(t);
          final home = GlassHost(
            brightness: Brightness.dark,
            accent: orange,
            // A host within it that says no more than its style leaves the rest as it is.
            child: GlassHost(style: GlassStyle.ice, child: part),
          );
          await t.pumpWidget(app(Brightness.light, home, own: own));
          open();
          await t.pumpAndSettle();
          void held() {
            expect(heard.light, Brightness.dark);
            expect(pale(heard.ink), isTrue);
            expect(heard.accent, orange.dark);
            expect(heard.style, GlassStyle.ice);
          }

          held();
          await t.pumpWidget(app(Brightness.dark, home, own: own));
          await t.pumpAndSettle();
          await t.pumpWidget(app(Brightness.light, home, own: own));
          await t.pumpAndSettle();
          held();
        },
      );
    }
  }
}
