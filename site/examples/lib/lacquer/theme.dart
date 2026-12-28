import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:stint_lacquer/design/theme.dart';

import '../preview_platform.dart';

export 'package:lacquer_ui/lacquer_ui.dart' show lacquerLoadFonts;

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
      final own = siteTheme(preset, palette, brightness);
      final theme = own.copyWith(
        density: previewDensity(
          context,
          own.density,
          compact: LacquerDensity.compact,
          standard: LacquerDensity.standard,
          fixed: preset == 'deco_office',
        ),
      );
      return LacquerApp(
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
