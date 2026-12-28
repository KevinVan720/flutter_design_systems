import 'package:minimal_ui/minimal_ui.dart';
import 'package:stint_minimal/design/theme.dart';

import '../preview_platform.dart';

export 'package:stint_minimal/fonts.dart' show loadMinimalSiteFonts;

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
          compact: MinimalDensity.compact,
          standard: MinimalDensity.standard,
          fixed: preset == 'console',
        ),
      );
      return MinimalApp(
        light: theme,
        dark: theme,
        brightness: brightness,
        navigatorKey: navigator,
        builder: builder,
        home: home,
        debugShowCheckedModeBanner: false,
      );
    },
  );
}
