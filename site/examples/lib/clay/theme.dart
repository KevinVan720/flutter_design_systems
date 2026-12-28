import 'package:clay_ui/clay_ui.dart';
import 'package:stint_clay/design/theme.dart';

import '../preview_platform.dart';

export 'package:clay_ui/clay_ui.dart' show clayLoadFonts;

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
          compact: ClayDensity.compact,
          standard: ClayDensity.standard,
          fixed: preset == 'stone',
        ),
      );
      return ClayApp(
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
