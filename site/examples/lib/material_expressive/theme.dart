import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:stint_core/stint_core.dart' show shownDensity;
import 'package:stint_material_expressive/design/theme.dart';
export 'package:material_expressive_ui/material_expressive_ui.dart'
    show expressiveLoadFonts;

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
      final own = siteThemeOn(context, preset, palette, brightness);
      final theme = own.copyWith(
        density: shownDensity(
          context,
          own.density,
          compact: ExpressiveDensity.compact,
          standard: ExpressiveDensity.standard,
        ),
      );
      return ExpressiveApp(
        theme: theme,
        darkTheme: theme,
        brightness: brightness,
        navigatorKey: navigator,
        builder: builder,
        home: home,
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
