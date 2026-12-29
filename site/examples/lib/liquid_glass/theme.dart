import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    hide loadGlass;
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart'
    as look
    show loadGlass;
import 'package:stint_liquid_glass_design/design/settings.dart';
import 'package:stint_liquid_glass_design/design/theme.dart';
import 'package:ui_core/ui_core.dart' show rawLoadFonts;

/// The glass, and the typeface the code block's example names: a browser has
/// no fixed-width one of its own.
Future<void> loadGlass() => Future.wait([
  look.loadGlass(),
  rawLoadFonts(const {
    'Roboto Mono': [
      'packages/material_expressive_ui/assets/fonts/RobotoMono-Regular.ttf',
    ],
  }),
]);

Widget wrapLook(
  Brightness brightness,
  String? preset,
  String? palette,
  GlobalKey<NavigatorState> navigator,
  TransitionBuilder builder,
  Widget home,
) {
  return Builder(
    builder: (context) {
      final glass = siteSettings.on(context, (
        style: siteGlassStyle(preset),
        tint: 0,
      ));
      return GlassApp(
        brightness: brightness,
        accent: siteAccent(palette),
        style: glass.style,
        tintAmount: glass.tint,
        navigatorKey: navigator,
        builder: builder,
        home: home,
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
