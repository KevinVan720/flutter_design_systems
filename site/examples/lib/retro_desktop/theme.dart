import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_retro_desktop/design/theme.dart';

import '../preview_platform.dart';

export 'package:retro_desktop_ui/retro_desktop_ui.dart'
    show retroDesktopLoadFonts;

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
          compact: RetroDesktopDensity.compact,
          standard: RetroDesktopDensity.standard,
          fixed: preset == 'teal-desk' || preset == 'graphite',
        ),
      );
      return RetroDesktopApp(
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
