import 'package:frosted_ui/frosted_ui.dart';
import 'package:stint_core/stint_core.dart' show shownDensity;
import 'package:stint_frosted/design/theme.dart';
export 'package:frosted_ui/frosted_ui.dart' show frostedLoadFonts;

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
          compact: FrostedDensity.compact,
          standard: FrostedDensity.standard,
          fixed: preset == 'studio',
        ),
      );
      return FrostedApp(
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
